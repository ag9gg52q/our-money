from decimal import Decimal

import pytest
from django.db import IntegrityError

from categories.models import Category
from entry_templates.models import EntryTemplate
from households.services import create_household
from income_sources.models import IncomeSource
from subcategories.models import Subcategory
from users.models import User

pytestmark = pytest.mark.django_db

EXPENSE = EntryTemplate.Kind.EXPENSE
INCOME = EntryTemplate.Kind.INCOME


@pytest.fixture
def person():
    user = User.objects.create_user(username='ion', password='x')
    create_household(user=user, name='Familia Popescu')
    return user


@pytest.fixture
def household(person):
    return person.household


@pytest.fixture
def category(household):
    return Category.objects.create(household=household, name='Locuință')


@pytest.fixture
def subcategory(category):
    return Subcategory.objects.create(category=category, name='Chirie')


@pytest.fixture
def income_source(household):
    return IncomeSource.objects.create(household=household, name='Salariu')


def make_template(household, **fields):
    data = {'household': household, 'kind': EXPENSE, 'name': 'Chirie'}
    data.update(fields)
    return EntryTemplate.objects.create(**data)


def test_template_with_only_name_and_kind_is_saved(household):
    template = make_template(household)

    template.refresh_from_db()
    assert template.person is None
    assert template.amount is None
    assert template.category is None
    assert template.subcategory is None
    assert template.income_source is None
    assert template.store == ''
    assert template.note == ''
    assert str(template) == 'Chirie'


def test_expense_template_keeps_all_its_fields(household, person, category, subcategory):
    template = make_template(
        household,
        person=person,
        amount=Decimal('2200.00'),
        category=category,
        subcategory=subcategory,
        store='Proprietar',
        note='Chirie lunară',
    )

    template.refresh_from_db()
    assert template.category == category
    assert template.subcategory == subcategory
    assert template.amount == Decimal('2200.00')


def test_income_template_keeps_its_source(household, person, income_source):
    template = make_template(
        household, kind=INCOME, name='Salariu', person=person, income_source=income_source
    )

    template.refresh_from_db()
    assert template.income_source == income_source


def test_templates_are_ordered_by_name(household):
    make_template(household, name='Internet')
    make_template(household, name='Carburant')

    assert [t.name for t in EntryTemplate.objects.all()] == ['Carburant', 'Internet']


def test_duplicate_name_for_same_kind_is_rejected_ignoring_case(household):
    make_template(household, name='Chirie')

    with pytest.raises(IntegrityError):
        make_template(household, name='CHIRIE')


def test_same_name_is_allowed_for_other_kind(household):
    make_template(household, name='Bonus')
    make_template(household, kind=INCOME, name='Bonus')

    assert EntryTemplate.objects.count() == 2


def test_same_name_is_allowed_in_other_household(household):
    other = User.objects.create_user(username='maria', password='x')
    create_household(user=other, name='Familia Ionescu')

    make_template(household, name='Chirie')
    make_template(other.household, name='Chirie')

    assert EntryTemplate.objects.count() == 2


@pytest.mark.parametrize('amount', [Decimal('0'), Decimal('-5.00')])
def test_non_positive_amount_is_rejected_by_database(household, amount):
    with pytest.raises(IntegrityError):
        make_template(household, amount=amount)


@pytest.mark.parametrize('field', ['category', 'subcategory', 'store'])
def test_income_template_with_expense_fields_is_rejected(household, category, subcategory, field):
    values = {'category': category, 'subcategory': subcategory, 'store': 'Kaufland'}

    with pytest.raises(IntegrityError):
        make_template(household, kind=INCOME, name='Salariu', **{field: values[field]})


def test_expense_template_with_income_source_is_rejected(household, income_source):
    with pytest.raises(IntegrityError):
        make_template(household, income_source=income_source)


def test_unknown_kind_is_rejected_by_database(household):
    with pytest.raises(IntegrityError):
        make_template(household, kind='transfer')


def test_deleting_income_source_empties_the_field(household, income_source):
    template = make_template(household, kind=INCOME, income_source=income_source)

    income_source.delete()

    template.refresh_from_db()
    assert template.income_source is None


def test_deleting_household_deletes_its_templates(household):
    make_template(household)

    household.delete()

    assert not EntryTemplate.objects.exists()
