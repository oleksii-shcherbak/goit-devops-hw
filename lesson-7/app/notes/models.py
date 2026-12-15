"""Define the notes stored in PostgreSQL."""

from django.db import models


class Note(models.Model):
    """A short note entered by a visitor."""

    text = models.CharField(max_length=240)
