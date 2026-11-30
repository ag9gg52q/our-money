from .models import EntryTemplate


def household_entry_templates(*, household_id, kind=None):
    templates = EntryTemplate.objects.filter(household_id=household_id)

    if kind:
        templates = templates.filter(kind=kind)

    return templates.select_related('person', 'category', 'subcategory', 'income_source')
