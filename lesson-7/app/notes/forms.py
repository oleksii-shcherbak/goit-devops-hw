"""Validate new notes."""

from typing import ClassVar

from django import forms

from notes.models import Note


class NoteForm(forms.ModelForm):
    """Collect and validate text for a new note."""

    class Meta:
        """Expose the note text as a single multiline input."""

        model = Note
        fields = ("text",)
        labels: ClassVar[dict[str, str]] = {"text": "New note"}
        widgets: ClassVar[dict[str, forms.Widget]] = {
            "text": forms.Textarea(attrs={"rows": 3})
        }
