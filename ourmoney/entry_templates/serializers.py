from collections.abc import Mapping
from decimal import Decimal

from rest_framework import serializers

from categories.selectors import household_categories
from expenses.serializers import with_current
from households.selectors import household_members
from income_sources.selectors import household_income_sources
from subcategories.selectors import household_subcategories

from .models import EntryTemplate

# Câmpuri opționale care, lăsate goale în formular, vin ca '' și trebuie tratate ca None.
NULLABLE_FIELDS = ('person', 'amount', 'category', 'subcategory', 'income_source')
EXPENSE_ONLY_FIELDS = ('category', 'subcategory', 'store')
NOT_FOR_INCOME = 'Câmpul nu se folosește la un template de venit.'
NOT_FOR_EXPENSE = 'Câmpul nu se folosește la un template de cheltuială.'


class EntryTemplateSerializer(serializers.ModelSerializer):
    person_name = serializers.CharField(source='person.username', read_only=True, default=None)
    category_name = serializers.CharField(source='category.name', read_only=True, default=None)
    subcategory_name = serializers.CharField(
        source='subcategory.name', read_only=True, default=None
    )
    income_source_name = serializers.CharField(
        source='income_source.name', read_only=True, default=None
    )

    class Meta:
        model = EntryTemplate
        fields = (
            'id',
            'kind',
            'name',
            'person',
            'person_name',
            'amount',
            'note',
            'category',
            'category_name',
            'subcategory',
            'subcategory_name',
            'store',
            'income_source',
            'income_source_name',
        )
        read_only_fields = ('id',)
        extra_kwargs = {
            'amount': {'min_value': Decimal('0.01')},
        }

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        household_id = self.context['request'].user.household_id
        current = self.instance if isinstance(self.instance, EntryTemplate) else None

        self.fields['person'].queryset = with_current(
            household_members(household_id=household_id),
            getattr(current, 'person_id', None),
        )
        self.fields['category'].queryset = with_current(
            household_categories(household_id=household_id).filter(is_active=True),
            getattr(current, 'category_id', None),
        )
        self.fields['subcategory'].queryset = with_current(
            household_subcategories(household_id=household_id).filter(is_active=True),
            getattr(current, 'subcategory_id', None),
        )
        self.fields['income_source'].queryset = with_current(
            household_income_sources(household_id=household_id).filter(is_active=True),
            getattr(current, 'income_source_id', None),
        )
        # Tipul se alege doar la creare; la editare un `kind` trimis e ignorat.
        if current is not None:
            self.fields['kind'].read_only = True

    def to_internal_value(self, data):
        if isinstance(data, Mapping):
            data = {**data, **{f: None for f in NULLABLE_FIELDS if data.get(f) == ''}}
        return super().to_internal_value(data)

    def validate(self, attrs):
        def value(field, empty=None):
            return attrs.get(field, getattr(self.instance, field, empty))

        kind = value('kind')
        self._validate_unique_name(kind=kind, name=value('name'))

        if kind == EntryTemplate.Kind.INCOME:
            errors = {f: NOT_FOR_INCOME for f in EXPENSE_ONLY_FIELDS if value(f)}
            if errors:
                raise serializers.ValidationError(errors)
            return attrs

        if value('income_source') is not None:
            raise serializers.ValidationError({'income_source': NOT_FOR_EXPENSE})

        category = value('category')
        subcategory = value('subcategory')
        if subcategory is not None:
            if category is None:
                raise serializers.ValidationError({'subcategory': 'Alege mai întâi categoria.'})
            if subcategory.category_id != category.id:
                raise serializers.ValidationError(
                    {'subcategory': 'Subcategoria nu aparține categoriei alese.'}
                )
        return attrs

    def _validate_unique_name(self, *, kind, name):
        household_id = self.context['request'].user.household_id
        duplicates = EntryTemplate.objects.filter(
            household_id=household_id, kind=kind, name__iexact=name
        )
        if self.instance is not None:
            duplicates = duplicates.exclude(pk=self.instance.pk)
        if duplicates.exists():
            raise serializers.ValidationError(
                {'name': 'Există deja un template cu acest nume pentru acest tip.'}
            )


class EntryTemplateFilterSerializer(serializers.Serializer):
    kind = serializers.ChoiceField(choices=EntryTemplate.Kind.choices, required=False)
