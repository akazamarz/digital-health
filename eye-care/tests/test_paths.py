from pathlib import Path

from eye_care.paths import project_root, sound_path, sounds_dir


def test_project_root_is_eye_care_folder():
    root = project_root()
    assert root.name == "eye-care"
    assert (root / "src" / "eye_care").is_dir()


def test_sounds_dir_contains_expected_files():
    sounds = sounds_dir()
    assert sounds.name == "sounds"
    assert sound_path("look_away.wav").parent == sounds


def test_sound_path_builds_filename():
    path = sound_path("look_back.wav")
    assert path.name == "look_back.wav"
    assert isinstance(path, Path)
