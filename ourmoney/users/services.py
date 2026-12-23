import logging

from rest_framework.authtoken.models import Token

from .models import User

logger = logging.getLogger(__name__)


def register_user(*, username, password, email='', first_name='', last_name=''):
    return User.objects.create_user(
        username=username,
        password=password,
        email=email,
        first_name=first_name,
        last_name=last_name,
    )


def issue_token(*, user):
    """Întoarce token-ul userului pentru aplicația mobilă; îl creează la primul login."""
    token, created = Token.objects.get_or_create(user=user)
    logger.info('Token emis pentru utilizatorul %s.', user.id)
    logger.debug('Token %s pentru utilizatorul %s.', 'nou' if created else 'existent', user.id)
    return token


def revoke_token(*, token):
    """Șterge token-ul: aplicația care îl folosea nu mai este autentificată."""
    user_id = token.user_id
    token.delete()
    logger.info('Token revocat pentru utilizatorul %s.', user_id)
