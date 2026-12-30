import pytest
from django.urls import reverse
from rest_framework.authtoken.models import Token
from rest_framework.test import APIClient

from conftest import PASSWORD, set_csrf_header
from users.services import issue_token

pytestmark = pytest.mark.django_db
URL = reverse('auth-password')
ME_URL = reverse('auth-me')
NEW_PASSWORD = 'AltaParola2027!y'


def token_client(key):
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f'Token {key}')
    return client


def web_login(client, password=PASSWORD):
    client.post(reverse('auth-login'), {'username': 'ion', 'password': password}, format='json')
    set_csrf_header(client)  # Django schimbă token-ul CSRF la login


def change(client, current=PASSWORD, new=NEW_PASSWORD):
    return client.post(URL, {'current_password': current, 'new_password': new}, format='json')


# --- Web (sesiune) ------------------------------------------------------------------------


def test_web_change_keeps_session_and_revokes_mobile_token(csrf_client, user):
    old_token = issue_token(user=user).key
    web_login(csrf_client)

    response = change(csrf_client)

    assert response.status_code == 200
    assert response.json() == {}
    user.refresh_from_db()
    assert user.check_password(NEW_PASSWORD)
    # Sesiunea curentă rămâne validă.
    assert csrf_client.get(ME_URL).status_code == 200
    # Token-ul mobil e șters, deci telefonul (pierdut) nu mai are acces.
    assert not Token.objects.filter(user=user).exists()
    assert token_client(old_token).get(ME_URL).status_code == 403


def test_web_change_closes_other_sessions(csrf_client, user):
    other = APIClient(enforce_csrf_checks=True)
    other.get(reverse('auth-csrf'))
    set_csrf_header(other)
    web_login(other)
    web_login(csrf_client)

    change(csrf_client)

    assert other.get(ME_URL).status_code == 403


def test_web_change_requires_csrf(csrf_client, user):
    web_login(csrf_client)
    csrf_client.credentials()  # fără header CSRF

    assert change(csrf_client).status_code == 403
    user.refresh_from_db()
    assert user.check_password(PASSWORD)


# --- Mobil (token) ------------------------------------------------------------------------


def test_mobile_change_returns_new_token(user):
    old_token = issue_token(user=user).key
    client = token_client(old_token)

    response = change(client)

    assert response.status_code == 200
    new_token = response.json()['token']
    assert new_token != old_token
    assert token_client(new_token).get(ME_URL).status_code == 200
    assert token_client(old_token).get(ME_URL).status_code == 403


# --- Validare -----------------------------------------------------------------------------


def test_wrong_current_password(user):
    client = token_client(issue_token(user=user).key)

    response = change(client, current='gresita')

    assert response.status_code == 400
    assert response.json()['current_password'] == ['Parola actuală este greșită.']
    user.refresh_from_db()
    assert user.check_password(PASSWORD)
    assert Token.objects.filter(user=user).exists()


@pytest.mark.parametrize('new', ['scurta', '12345678901', 'password123'])
def test_weak_new_password(user, new):
    client = token_client(issue_token(user=user).key)

    response = change(client, new=new)

    assert response.status_code == 400
    assert response.json()['new_password']
    user.refresh_from_db()
    assert user.check_password(PASSWORD)


def test_missing_fields(user):
    client = token_client(issue_token(user=user).key)

    response = client.post(URL, {}, format='json')

    assert response.status_code == 400
    assert set(response.json()) == {'current_password', 'new_password'}


def test_requires_authentication(api_client):
    assert change(api_client).status_code == 403
