"""Render the notes page and handle new notes."""

from django.http import HttpRequest, HttpResponse
from django.shortcuts import redirect, render
from django.views.decorators.http import require_http_methods

from notes.forms import NoteForm
from notes.models import Note


@require_http_methods(["GET", "HEAD", "POST"])
def note_list(request: HttpRequest) -> HttpResponse:
    """Save a valid submitted note or show the latest notes."""
    form = NoteForm(request.POST if request.method == "POST" else None)
    if request.method == "POST" and form.is_valid():
        form.save()
        return redirect("note-list")

    return render(
        request,
        "notes/note_list.html",
        {"form": form, "notes": Note.objects.order_by("-pk")},
    )
