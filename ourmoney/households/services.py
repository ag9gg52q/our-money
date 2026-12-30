import logging

from django.db import transaction
from rest_framework.exceptions import ValidationError

from users.models import User

from .models import Household

logger = logging.getLogger(__name__)

LAST_MEMBER_MESSAGE = 'Ești singurul membru al gospodăriei, deci nu poți ieși.'
LAST_ADMIN_MESSAGE = 'Promovează alt membru la administrator înainte să ieși.'


@transaction.atomic
def create_household(*, user, name):
    household = Household.objects.create(name=name)
    user.household = household
    user.role = User.Role.ADMIN
    user.save(update_fields=['household', 'role'])
    return household


def join_household(*, user, household):
    user.household = household
    user.role = User.Role.USER
    user.save(update_fields=['household', 'role'])
    return household


def make_admin(*, member):
    if member.role == User.Role.ADMIN:
        raise ValidationError({'non_field_errors': ['Membrul este deja administrator.']})
    member.role = User.Role.ADMIN
    member.save(update_fields=['role'])
    return member


def update_household(*, household, name):
    household.name = name
    household.save(update_fields=['name'])
    return household


@transaction.atomic
def leave_household(*, user):
    """Scoate userul din gospodărie. Datele introduse de el rămân în gospodărie.

    Gospodăria nu poate rămâne fără membri sau fără administrator.
    """
    others = (
        User.objects.select_for_update().filter(household_id=user.household_id).exclude(pk=user.pk)
    )
    if not others.exists():
        logger.warning('Utilizatorul %s nu poate ieși: e ultimul membru.', user.id)
        raise ValidationError({'non_field_errors': [LAST_MEMBER_MESSAGE]})
    if user.role == User.Role.ADMIN and not others.filter(role=User.Role.ADMIN).exists():
        logger.warning('Utilizatorul %s nu poate ieși: e singurul administrator.', user.id)
        raise ValidationError({'non_field_errors': [LAST_ADMIN_MESSAGE]})

    household_id = user.household_id
    user.household = None
    user.role = ''
    user.save(update_fields=['household', 'role'])
    logger.info('Utilizatorul %s a ieșit din gospodăria %s.', user.id, household_id)
