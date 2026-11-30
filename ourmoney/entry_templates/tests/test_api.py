import pytest
from django.urls import reverse
from rest_framework.test import APIClient

from categories.models import Category
from entry_templates.models import EntryTemplate
from households.services import create_household, join_household
from income_sources.models import IncomeSource
from subcategories.models import Subcategory
from users.models import User

pytestmark = pytest.mark.django_db
LIST_URL = reverse('entry-template-list')

EXPENSE = EntryTemplate.Kind.EXPENSE
INCOME = EntryTemplate.Kind.INCOME


@pytest.fixture
def admin():
    user = User.objects.create_user(username='admin', password='x')
    create_household(user=user, name='Familia Popescu')
    return user


@pytest.fixture
def member(admin):
    user = User.objects.create_user(username='membru', password='x')
    join_household(user=user, household=admin.household)
    return user


@pytest.fixture
def other_admin():
    user = User.objects.create_user(username='vecin', password='x')
    create_household(user=user, name='Familia Ionescu')
    return user


@pytest.fixture
def category(admin):
    return Category.objects.create(household=admin.household, name='Locuință')


@pytest.fixture
def subcategory(category):
    return Subcategory.objects.create(category=category, name='Chirie')


@pytest.fixture
def salary(admin):
    return IncomeSource.objects.create(household=admin.household, name='Salariu')


def client_for(user):
    client = APIClient()
    client.force_authenticate(user=user)
    return client


def detail_url(template):
    return reverse('entry-template-detail', args=[template.pk])


def make_template(household, **fields):
    data = {'household': household, 'kind': EXPENSE, 'name': 'Chirie'}
    data.update(fields)
    return EntryTemplate.objects.create(**data)


# --- Acces ---


def test_anonymous_user_is_rejected():
    response = APIClient().get(LIST_URL)

    assert response.status_code == 403


def test_user_without_household_is_rejected():
    user = User.objects.create_user(username='nou', password='x')

    response = client_for(user).get(LIST_URL)

    assert response.status_code == 403
    assert response.data['detail'] == 'Nu faci parte dintr-o gospodărie.'


def test_member_can_list_templates(admin, member):
    make_template(admin.household)

    response = client_for(member).get(LIST_URL)

    assert response.status_code == 200
    assert [t['name'] for t in response.data] == ['Chirie']


def test_member_cannot_create_template(member):
    response = client_for(member).post(LIST_URL, {'kind': EXPENSE, 'name': 'Chirie'})

    assert response.status_code == 403
    assert not EntryTemplate.objects.exists()


def test_member_cannot_update_template(admin, member):
    template = make_template(admin.household)

    response = client_for(member).patch(detail_url(template), {'name': 'Altul'})

    assert response.status_code == 403
    template.refresh_from_db()
    assert template.name == 'Chirie'


def test_member_cannot_delete_template(admin, member):
    template = make_template(admin.household)

    response = client_for(member).delete(detail_url(template))

    assert response.status_code == 403
    assert EntryTemplate.objects.filter(pk=template.pk).exists()


# --- Listă ---


def test_list_contains_only_own_household_templates(admin, other_admin):
    make_template(admin.household, name='Al nostru')
    make_template(other_admin.household, name='Al vecinului')

    response = client_for(admin).get(LIST_URL)

    assert [t['name'] for t in response.data] == ['Al nostru']


def test_list_is_ordered_by_name(admin):
    make_template(admin.household, name='Internet')
    make_template(admin.household, name='Carburant')

    response = client_for(admin).get(LIST_URL)

    assert [t['name'] for t in response.data] == ['Carburant', 'Internet']


@pytest.mark.parametrize(('kind', 'expected'), [(EXPENSE, ['Chirie']), (INCOME, ['Salariu'])])
def test_list_can_be_filtered_by_kind(admin, kind, expected):
    make_template(admin.household, name='Chirie')
    make_template(admin.household, kind=INCOME, name='Salariu')

    response = client_for(admin).get(LIST_URL, {'kind': kind})

    assert response.status_code == 200
    assert [t['name'] for t in response.data] == expected


def test_list_rejects_unknown_kind(admin):
    response = client_for(admin).get(LIST_URL, {'kind': 'transfer'})

    assert response.status_code == 400
    assert 'kind' in response.data


def test_list_returns_names_for_display(admin, category, subcategory):
    make_template(
        admin.household, person=admin, category=category, subcategory=subcategory, amount='2200'
    )

    response = client_for(admin).get(LIST_URL)

    template = response.data[0]
    assert template['kind'] == EXPENSE
    assert template['person_name'] == 'admin'
    assert template['category_name'] == 'Locuință'
    assert template['subcategory_name'] == 'Chirie'
    assert template['income_source_name'] is None
    assert template['amount'] == '2200.00'


# --- Adăugare ---


def test_admin_creates_expense_template(admin, category, subcategory):
    data = {
        'kind': EXPENSE,
        'name': 'Chirie',
        'person': str(admin.id),
        'amount': '2200.00',
        'category': str(category.id),
        'subcategory': str(subcategory.id),
        'store': 'Proprietar',
        'note': 'Chirie lunară',
    }

    response = client_for(admin).post(LIST_URL, data, format='json')

    assert response.status_code == 201
    template = EntryTemplate.objects.get()
    assert template.household == admin.household
    assert template.subcategory == subcategory
    assert response.data['id'] == str(template.id)
    assert response.data['category_name'] == 'Locuință'


def test_admin_creates_income_template(admin, salary):
    data = {'kind': INCOME, 'name': 'Salariu', 'income_source': str(salary.id)}

    response = client_for(admin).post(LIST_URL, data, format='json')

    assert response.status_code == 201
    assert EntryTemplate.objects.get().income_source == salary


def test_admin_creates_template_from_empty_form_fields(admin):
    data = {
        'kind': EXPENSE,
        'name': 'Cumpărături',
        'person': '',
        'amount': '',
        'category': '',
        'subcategory': '',
        'store': '',
        'note': '',
    }

    response = client_for(admin).post(LIST_URL, data, format='json')

    assert response.status_code == 201
    template = EntryTemplate.objects.get()
    assert template.amount is None
    assert template.category is None


def test_create_with_invalid_data_returns_field_errors(admin, salary):
    data = {'kind': EXPENSE, 'name': 'Chirie', 'income_source': str(salary.id)}

    response = client_for(admin).post(LIST_URL, data, format='json')

    assert response.status_code == 400
    assert set(response.data) == {'income_source'}
    assert not EntryTemplate.objects.exists()


def test_create_with_duplicate_name_returns_400(admin):
    make_template(admin.household, name='Chirie')

    response = client_for(admin).post(LIST_URL, {'kind': EXPENSE, 'name': 'chirie'})

    assert response.status_code == 400
    assert 'name' in response.data


def test_household_cannot_be_chosen_by_client(admin, other_admin):
    data = {'kind': EXPENSE, 'name': 'Chirie', 'household': str(other_admin.household.id)}

    response = client_for(admin).post(LIST_URL, data, format='json')

    assert response.status_code == 201
    assert EntryTemplate.objects.get().household == admin.household


def test_create_requires_csrf(admin):
    client = APIClient(enforce_csrf_checks=True)
    client.force_login(admin)

    response = client.post(LIST_URL, {'kind': EXPENSE, 'name': 'Chirie'})

    assert response.status_code == 403
    assert not EntryTemplate.objects.exists()


# --- Editare ---


def test_admin_updates_template(admin, category, subcategory):
    template = make_template(admin.household)

    response = client_for(admin).patch(
        detail_url(template),
        {
            'name': 'Chirie apartament',
            'category': str(category.id),
            'subcategory': str(subcategory.id),
        },
        format='json',
    )

    assert response.status_code == 200
    template.refresh_from_db()
    assert template.name == 'Chirie apartament'
    assert template.subcategory == subcategory
    assert response.data['subcategory_name'] == 'Chirie'


def test_update_can_clear_optional_fields(admin, category):
    template = make_template(admin.household, category=category, amount='100')

    response = client_for(admin).patch(
        detail_url(template), {'category': '', 'amount': ''}, format='json'
    )

    assert response.status_code == 200
    template.refresh_from_db()
    assert template.category is None
    assert template.amount is None


def test_update_ignores_kind(admin):
    template = make_template(admin.household)

    response = client_for(admin).patch(
        detail_url(template), {'kind': INCOME, 'note': 'x'}, format='json'
    )

    assert response.status_code == 200
    template.refresh_from_db()
    assert template.kind == EXPENSE
    assert template.note == 'x'


def test_update_with_invalid_data_returns_400(admin):
    template = make_template(admin.household)

    response = client_for(admin).patch(detail_url(template), {'amount': '0'}, format='json')

    assert response.status_code == 400
    assert 'amount' in response.data


def test_template_of_other_household_cannot_be_updated(admin, other_admin):
    template = make_template(other_admin.household)

    response = client_for(admin).patch(detail_url(template), {'name': 'Furat'}, format='json')

    assert response.status_code == 404
    template.refresh_from_db()
    assert template.name == 'Chirie'


# --- Ștergere ---


def test_admin_deletes_template(admin):
    template = make_template(admin.household)

    response = client_for(admin).delete(detail_url(template))

    assert response.status_code == 204
    assert not EntryTemplate.objects.exists()


def test_template_of_other_household_cannot_be_deleted(admin, other_admin):
    template = make_template(other_admin.household)

    response = client_for(admin).delete(detail_url(template))

    assert response.status_code == 404
    assert EntryTemplate.objects.filter(pk=template.pk).exists()
