from decimal import Decimal
from types import SimpleNamespace

import pytest

from categories.models import Category
from entry_templates.models import EntryTemplate
from entry_templates.serializers import EntryTemplateFilterSerializer, EntryTemplateSerializer
from households.services import create_household, join_household
from income_sources.models import IncomeSource
from subcategories.models import Subcategory
from users.models import User

pytestmark = pytest.mark.django_db

EXPENSE = EntryTemplate.Kind.EXPENSE
INCOME = EntryTemplate.Kind.INCOME


@pytest.fixture
def admin():
    user = User.objects.create_user(username='ion', password='x')
    create_household(user=user, name='Familia Popescu')
    return user


@pytest.fixture
def household(admin):
    return admin.household


@pytest.fixture
def member(household):
    user = User.objects.create_user(username='maria', password='x')
    join_household(user=user, household=household)
    return user


@pytest.fixture
def stranger():
    """Un user dintr-o altă gospodărie."""
    user = User.objects.create_user(username='vlad', password='x')
    create_household(user=user, name='Familia Ionescu')
    return user


@pytest.fixture
def category(household):
    return Category.objects.create(household=household, name='Locuință')


@pytest.fixture
def subcategory(category):
    return Subcategory.objects.create(category=category, name='Chirie')


@pytest.fixture
def income_source(household):
    return IncomeSource.objects.create(household=household, name='Salariu')


def make_serializer(user, data, instance=None):
    """Serializer-ul primește userul prin request, ca într-un view."""
    return EntryTemplateSerializer(
        instance=instance,
        data=data,
        partial=instance is not None,
        context={'request': SimpleNamespace(user=user)},
    )


def make_template(household, **fields):
    data = {'household': household, 'kind': EXPENSE, 'name': 'Chirie'}
    data.update(fields)
    return EntryTemplate.objects.create(**data)


# --- Creare ---


def test_template_with_only_name_and_kind_is_valid(admin):
    serializer = make_serializer(admin, {'kind': EXPENSE, 'name': 'Chirie'})

    assert serializer.is_valid(), serializer.errors


def test_full_expense_template_is_valid(admin, category, subcategory):
    data = {
        'kind': EXPENSE,
        'name': 'Chirie',
        'person': str(admin.id),
        'amount': '2200.00',
        'note': 'Chirie lunară',
        'category': str(category.id),
        'subcategory': str(subcategory.id),
        'store': 'Proprietar',
    }
    serializer = make_serializer(admin, data)

    assert serializer.is_valid(), serializer.errors
    assert serializer.validated_data['amount'] == Decimal('2200.00')
    assert serializer.validated_data['subcategory'] == subcategory


def test_full_income_template_is_valid(admin, income_source):
    data = {
        'kind': INCOME,
        'name': 'Salariu',
        'person': str(admin.id),
        'amount': '5000',
        'income_source': str(income_source.id),
    }
    serializer = make_serializer(admin, data)

    assert serializer.is_valid(), serializer.errors


@pytest.mark.parametrize('field', ['kind', 'name'])
def test_kind_and_name_are_required_on_create(admin, field):
    data = {'kind': EXPENSE, 'name': 'Chirie'}
    del data[field]
    serializer = make_serializer(admin, data)

    assert not serializer.is_valid()
    assert field in serializer.errors


def test_unknown_kind_is_rejected(admin):
    serializer = make_serializer(admin, {'kind': 'transfer', 'name': 'Chirie'})

    assert not serializer.is_valid()
    assert 'kind' in serializer.errors


def test_empty_optional_fields_from_form_become_none(admin):
    data = {
        'kind': EXPENSE,
        'name': 'Cumpărături',
        'person': '',
        'amount': '',
        'category': '',
        'subcategory': '',
        'income_source': '',
    }
    serializer = make_serializer(admin, data)

    assert serializer.is_valid(), serializer.errors
    for field in ('person', 'amount', 'category', 'subcategory', 'income_source'):
        assert serializer.validated_data[field] is None


@pytest.mark.parametrize('amount', ['0', '-5'])
def test_non_positive_amount_is_rejected(admin, amount):
    serializer = make_serializer(admin, {'kind': EXPENSE, 'name': 'Chirie', 'amount': amount})

    assert not serializer.is_valid()
    assert set(serializer.errors) == {'amount'}


# --- Numele unic ---


def test_duplicate_name_for_same_kind_is_rejected_ignoring_case(admin, household):
    make_template(household, name='Chirie')
    serializer = make_serializer(admin, {'kind': EXPENSE, 'name': 'CHIRIE'})

    assert not serializer.is_valid()
    assert serializer.errors['name'] == ['Există deja un template cu acest nume pentru acest tip.']


def test_same_name_is_allowed_for_other_kind(admin, household):
    make_template(household, name='Bonus')
    serializer = make_serializer(admin, {'kind': INCOME, 'name': 'Bonus'})

    assert serializer.is_valid(), serializer.errors


def test_same_name_is_allowed_in_other_household(admin, stranger):
    make_template(stranger.household, name='Chirie')
    serializer = make_serializer(admin, {'kind': EXPENSE, 'name': 'Chirie'})

    assert serializer.is_valid(), serializer.errors


def test_template_keeps_its_own_name_on_update(admin, household):
    template = make_template(household, name='Chirie')
    serializer = make_serializer(admin, {'name': 'Chirie', 'note': 'nouă'}, instance=template)

    assert serializer.is_valid(), serializer.errors


def test_rename_to_existing_name_is_rejected(admin, household):
    make_template(household, name='Chirie')
    template = make_template(household, name='Internet')
    serializer = make_serializer(admin, {'name': 'chirie'}, instance=template)

    assert not serializer.is_valid()
    assert 'name' in serializer.errors


# --- Câmpurile potrivite cu tipul ---


def test_income_template_rejects_expense_fields(admin, category, subcategory):
    data = {
        'kind': INCOME,
        'name': 'Salariu',
        'category': str(category.id),
        'subcategory': str(subcategory.id),
        'store': 'Kaufland',
    }
    serializer = make_serializer(admin, data)

    assert not serializer.is_valid()
    assert set(serializer.errors) == {'category', 'subcategory', 'store'}


def test_expense_template_rejects_income_source(admin, income_source):
    data = {'kind': EXPENSE, 'name': 'Chirie', 'income_source': str(income_source.id)}
    serializer = make_serializer(admin, data)

    assert not serializer.is_valid()
    assert set(serializer.errors) == {'income_source'}


def test_subcategory_without_category_is_rejected(admin, subcategory):
    data = {'kind': EXPENSE, 'name': 'Chirie', 'subcategory': str(subcategory.id)}
    serializer = make_serializer(admin, data)

    assert not serializer.is_valid()
    assert serializer.errors['subcategory'] == ['Alege mai întâi categoria.']


def test_subcategory_from_other_category_is_rejected(admin, household, subcategory):
    other = Category.objects.create(household=household, name='Transport')
    data = {
        'kind': EXPENSE,
        'name': 'Chirie',
        'category': str(other.id),
        'subcategory': str(subcategory.id),
    }
    serializer = make_serializer(admin, data)

    assert not serializer.is_valid()
    assert serializer.errors['subcategory'] == ['Subcategoria nu aparține categoriei alese.']


def test_category_alone_is_valid(admin, category):
    data = {'kind': EXPENSE, 'name': 'Chirie', 'category': str(category.id)}
    serializer = make_serializer(admin, data)

    assert serializer.is_valid(), serializer.errors


# --- Editare ---


def test_kind_cannot_be_changed_on_update(admin, household):
    template = make_template(household, name='Chirie')
    serializer = make_serializer(admin, {'kind': INCOME, 'note': 'x'}, instance=template)

    assert serializer.is_valid(), serializer.errors
    assert 'kind' not in serializer.validated_data


def test_partial_update_checks_subcategory_against_saved_category(
    admin, household, category, subcategory
):
    template = make_template(household, category=category, subcategory=subcategory)
    other = Category.objects.create(household=household, name='Transport')
    serializer = make_serializer(admin, {'category': str(other.id)}, instance=template)

    assert not serializer.is_valid()
    assert 'subcategory' in serializer.errors


def test_partial_update_of_income_template_ignores_expense_checks(admin, household, income_source):
    template = make_template(household, kind=INCOME, name='Salariu', income_source=income_source)
    serializer = make_serializer(admin, {'amount': '100'}, instance=template)

    assert serializer.is_valid(), serializer.errors


# --- Izolarea pe gospodărie ---


@pytest.fixture
def foreign_data(stranger):
    category = Category.objects.create(household=stranger.household, name='Străină')
    return {
        'person': stranger,
        'category': category,
        'subcategory': Subcategory.objects.create(category=category, name='Străină'),
        'income_source': IncomeSource.objects.create(household=stranger.household, name='Străină'),
    }


@pytest.mark.parametrize('field', ['person', 'category', 'income_source'])
def test_data_from_other_household_is_rejected(admin, foreign_data, field):
    kind = INCOME if field == 'income_source' else EXPENSE
    data = {'kind': kind, 'name': 'X', field: str(foreign_data[field].id)}
    serializer = make_serializer(admin, data)

    assert not serializer.is_valid()
    assert field in serializer.errors


def test_subcategory_from_other_household_is_rejected(admin, foreign_data, category):
    data = {
        'kind': EXPENSE,
        'name': 'X',
        'category': str(category.id),
        'subcategory': str(foreign_data['subcategory'].id),
    }
    serializer = make_serializer(admin, data)

    assert not serializer.is_valid()
    assert 'subcategory' in serializer.errors


def test_household_member_can_be_chosen_as_person(admin, member):
    data = {'kind': EXPENSE, 'name': 'Chirie', 'person': str(member.id)}
    serializer = make_serializer(admin, data)

    assert serializer.is_valid(), serializer.errors


# --- Nomenclatoare dezactivate ---


def test_inactive_category_is_rejected_on_create(admin, category):
    category.is_active = False
    category.save()
    data = {'kind': EXPENSE, 'name': 'Chirie', 'category': str(category.id)}
    serializer = make_serializer(admin, data)

    assert not serializer.is_valid()
    assert 'category' in serializer.errors


def test_inactive_income_source_already_saved_is_kept_on_update(admin, household, income_source):
    template = make_template(household, kind=INCOME, name='Salariu', income_source=income_source)
    income_source.is_active = False
    income_source.save()
    data = {'income_source': str(income_source.id), 'note': 'x'}
    serializer = make_serializer(admin, data, instance=template)

    assert serializer.is_valid(), serializer.errors


# --- Afișare ---


def test_output_contains_names_for_display(admin, household, category, subcategory):
    template = make_template(
        household, person=admin, category=category, subcategory=subcategory, amount='55.00'
    )
    data = EntryTemplateSerializer(template, context={'request': SimpleNamespace(user=admin)}).data

    assert data['person_name'] == 'ion'
    assert data['category_name'] == 'Locuință'
    assert data['subcategory_name'] == 'Chirie'
    assert data['income_source_name'] is None
    assert data['amount'] == '55.00'


def test_output_names_are_none_when_fields_are_empty(admin, household):
    template = make_template(household)
    data = EntryTemplateSerializer(template, context={'request': SimpleNamespace(user=admin)}).data

    assert data['person_name'] is None
    assert data['category_name'] is None
    assert data['subcategory_name'] is None
    assert data['amount'] is None


# --- Filtrul listei ---


@pytest.mark.parametrize('params', [{}, {'kind': EXPENSE}, {'kind': INCOME}])
def test_filter_accepts_known_kinds(params):
    assert EntryTemplateFilterSerializer(data=params).is_valid()


def test_filter_rejects_unknown_kind():
    serializer = EntryTemplateFilterSerializer(data={'kind': 'transfer'})

    assert not serializer.is_valid()
    assert 'kind' in serializer.errors
