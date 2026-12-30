import pytest
from rest_framework.test import APIClient

from expenses.models import Expense
from households.models import Household
from users.models import User

pytestmark = pytest.mark.django_db
URL = '/api/v1/households/leave/'


@pytest.fixture
def household():
    return Household.objects.create(name='Familia Popescu')


def member(household, username, role):
    return User.objects.create_user(username=username, password='x', household=household, role=role)


def client_for(user):
    client = APIClient()
    client.force_authenticate(user=user)
    return client


def test_member_leaves(household):
    member(household, 'ana', User.Role.ADMIN)
    ion = member(household, 'ion', User.Role.USER)

    response = client_for(ion).post(URL)

    assert response.status_code == 204
    ion.refresh_from_db()
    assert ion.household is None
    assert ion.role == ''


def test_admin_leaves_when_another_admin_remains(household):
    member(household, 'ana', User.Role.ADMIN)
    maria = member(household, 'maria', User.Role.ADMIN)

    assert client_for(maria).post(URL).status_code == 204
    maria.refresh_from_db()
    assert maria.household is None


def test_only_admin_cannot_leave(household):
    ana = member(household, 'ana', User.Role.ADMIN)
    member(household, 'ion', User.Role.USER)

    response = client_for(ana).post(URL)

    assert response.status_code == 400
    assert response.json()['non_field_errors'] == [
        'Promovează alt membru la administrator înainte să ieși.'
    ]
    ana.refresh_from_db()
    assert ana.household == household


def test_last_member_cannot_leave(household):
    ana = member(household, 'ana', User.Role.ADMIN)

    response = client_for(ana).post(URL)

    assert response.status_code == 400
    assert response.json()['non_field_errors'] == [
        'Ești singurul membru al gospodăriei, deci nu poți ieși.'
    ]
    ana.refresh_from_db()
    assert ana.household == household


def test_data_stays_in_household(household):
    from categories.models import Category
    from subcategories.models import Subcategory

    member(household, 'ana', User.Role.ADMIN)
    ion = member(household, 'ion', User.Role.USER)
    category = Category.objects.create(household=household, name='Mâncare')
    subcategory = Subcategory.objects.create(category=category, name='Piață')
    expense = Expense.objects.create(
        household=household,
        person=ion,
        category=category,
        subcategory=subcategory,
        date='2026-12-01',
        amount='10.00',
        store='Piață',
    )

    client_for(ion).post(URL)

    expense.refresh_from_db()
    assert expense.household == household
    assert expense.person == ion


def test_without_household_is_forbidden():
    user = User.objects.create_user(username='singur', password='x')

    assert client_for(user).post(URL).status_code == 403


def test_requires_authentication(api_client):
    assert api_client.post(URL).status_code == 403
