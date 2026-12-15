"""Route requests to the notes page."""

from django.urls import path

from notes.views import note_list

urlpatterns = [path("", note_list, name="note-list")]
