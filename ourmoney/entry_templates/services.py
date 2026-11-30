from .models import EntryTemplate


def create_entry_template(*, household_id, data):
    entry_template = EntryTemplate.objects.create(household_id=household_id, **data)
    return entry_template


def update_entry_template(*, entry_template, data):
    for field, value in data.items():
        setattr(entry_template, field, value)
    entry_template.save(update_fields=[*data, 'updated_at'])
    return entry_template


def delete_entry_template(*, entry_template):
    entry_template.delete()
