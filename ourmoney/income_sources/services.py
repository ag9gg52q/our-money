from .models import IncomeSource

DEBT_INCOME_SOURCE = 'Datorie'


def create_income_source(*, household_id, name):
    income_source = IncomeSource.objects.create(name=name, household_id=household_id)
    return income_source


def update_income_source(*, income_source, data):
    for field, value in data.items():
        setattr(income_source, field, value)
    income_source.save(update_fields=list(data))
    return income_source


def debt_income_source(*, household_id):
    """Sursa de venit pentru datoriile întoarse, creată de aplicație la prima nevoie."""
    income_source, _ = IncomeSource.objects.get_or_create(
        household_id=household_id,
        name__iexact=DEBT_INCOME_SOURCE,
        defaults={'name': DEBT_INCOME_SOURCE},
    )
    return income_source
