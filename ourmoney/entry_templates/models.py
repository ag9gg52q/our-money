import uuid

from django.conf import settings
from django.db import models
from django.db.models.functions import Lower


class EntryTemplate(models.Model):
    class Kind(models.TextChoices):
        EXPENSE = 'expense', 'Cheltuială'
        INCOME = 'income', 'Venit'

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    household = models.ForeignKey(
        'households.Household', on_delete=models.CASCADE, related_name='entry_templates'
    )
    kind = models.CharField(choices=Kind.choices, max_length=10)
    name = models.CharField(max_length=50)
    person = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        related_name='entry_templates',
        on_delete=models.SET_NULL,
    )
    amount = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    note = models.CharField(max_length=255, blank=True)
    category = models.ForeignKey(
        'categories.Category',
        related_name='entry_templates',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
    )
    subcategory = models.ForeignKey(
        'subcategories.Subcategory',
        related_name='entry_templates',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
    )
    store = models.CharField(max_length=100, blank=True)
    income_source = models.ForeignKey(
        'income_sources.IncomeSource',
        related_name='entry_templates',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['name']
        constraints = [
            models.UniqueConstraint(
                'household',
                'kind',
                Lower('name'),
                name='unique_template_per_household_and_kind',
                violation_error_message=(
                    'Există deja un template cu acest nume în această gospodărie.'
                ),
            ),
            models.CheckConstraint(
                condition=models.Q(amount__isnull=True) | models.Q(amount__gt=0),
                name='template_amount_positive',
                violation_error_message='Suma trebuie să fie mai mare decât zero.',
            ),
            models.CheckConstraint(
                condition=(
                    models.Q(kind='expense', income_source__isnull=True)
                    | models.Q(
                        kind='income',
                        category__isnull=True,
                        subcategory__isnull=True,
                        store='',
                    )
                ),
                name='template_fields_match_kind',
                violation_error_message='Câmpurile template-ului nu se potrivesc cu tipul lui.',
            ),
        ]

    def __str__(self):
        return f'{self.name}'
