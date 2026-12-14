import pytest
from django.urls import reverse
from rest_framework.authtoken.models import Token
from rest_framework.test import APIClient

from categories.models import Category
from conftest import PASSWORD
from households.services import create_household
from users.models import User

pytestmark = pytest.mark.django_db
LOGIN_URL = reverse('auth-token-login')
LOGOUT_URL = reverse('auth-token-logout')
ME_URL = reverse('auth-me')


def token_client(key):
    """Client ca aplicația mobilă: trimite token-ul în header, fără cookie-uri și fără CSRF."""
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f'Token {key}')
    return client


def login(client, username='ion', password=PASSWORD):
    return client.post(LOGIN_URL, {'username': username, 'password': password}, format='json')


# --- Login pe token -----------------------------------------------------------------------


def test_token_login_returns_token_and_user(api_client, user):
    response = login(api_client)

    assert response.status_code == 200
    data = response.json()
    assert data['token'] == Token.objects.get(user=user).key
    assert data['user']['username'] == 'ion'
    assert data['user']['role'] is None
    assert data['user']['household'] is None


def test_token_login_returns_same_token_on_second_login(api_client, user):
    first = login(api_client).json()['token']
    second = login(APIClient()).json()['token']

    assert first == second
    assert Token.objects.filter(user=user).count() == 1


def test_token_login_does_not_create_session(api_client, user):
    response = login(api_client)

    assert response.status_code == 200
    assert 'sessionid' not in response.cookies


def test_token_login_wrong_password(api_client, user):
    response = login(api_client, password='gresita')

    assert response.status_code == 400
    assert response.json() == {'non_field_errors': ['Nume de utilizator sau parolă greșită.']}
    assert not Token.objects.exists()


def test_token_login_unknown_user(api_client):
    response = login(api_client, username='nimeni')

    assert response.status_code == 400
    assert not Token.objects.exists()


def test_token_login_missing_fields(api_client):
    response = api_client.post(LOGIN_URL, {}, format='json')

    assert response.status_code == 400
    assert set(response.json()) == {'username', 'password'}


def test_token_login_works_without_csrf(user):
    # Aplicația mobilă nu are cookie CSRF: login-ul pe token trebuie să meargă și cu CSRF activ.
    client = APIClient(enforce_csrf_checks=True)

    response = login(client)

    assert response.status_code == 200


# --- Folosirea token-ului -----------------------------------------------------------------


def test_me_with_token_returns_same_format_as_web(api_client, user):
    key = login(api_client).json()['token']

    response = token_client(key).get(ME_URL)

    assert response.status_code == 200
    assert response.json()['username'] == 'ion'
    assert set(response.json()) == {
        'id',
        'username',
        'email',
        'first_name',
        'last_name',
        'role',
        'household',
    }


def test_invalid_token_is_rejected_with_403():
    # Sesiunea e prima clasă de autentificare, deci cererile neautentificate primesc 403 (nu 401).
    response = token_client('cheie-inexistenta').get(ME_URL)

    assert response.status_code == 403


def test_token_sees_only_own_household_data(api_client):
    admin = User.objects.create_user(username='admin', password=PASSWORD)
    create_household(user=admin, name='Familia Popescu')
    other = User.objects.create_user(username='vecin', password=PASSWORD)
    create_household(user=other, name='Familia Ionescu')
    Category.objects.create(household=admin.household, name='Alimente')
    Category.objects.create(household=other.household, name='Transport')
    key = login(api_client, username='admin').json()['token']

    response = token_client(key).get(reverse('category-list'))

    assert response.status_code == 200
    assert [c['name'] for c in response.json()] == ['Alimente']


# --- Logout pe token ----------------------------------------------------------------------


def test_token_logout_deletes_token(api_client, user):
    key = login(api_client).json()['token']
    client = token_client(key)

    response = client.post(LOGOUT_URL)

    assert response.status_code == 204
    assert not Token.objects.exists()
    assert client.get(ME_URL).status_code == 403


def test_token_logout_without_token(api_client):
    # Aici singura clasă de autentificare e TokenAuthentication, deci anonimul primește 401.
    response = api_client.post(LOGOUT_URL)

    assert response.status_code == 401


def test_token_logout_with_session_only(csrf_client, user):
    # Un browser logat cu sesiune nu are token de șters: endpoint-ul acceptă doar token-ul.
    csrf_client.post(
        reverse('auth-login'), {'username': 'ion', 'password': PASSWORD}, format='json'
    )

    response = csrf_client.post(LOGOUT_URL)

    assert response.status_code == 401
