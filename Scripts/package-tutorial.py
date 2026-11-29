"""Package the final Xcode project from the code shown in the DocC walkthrough."""
import json
import sys
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]


def lessons(archive):
    data = archive / "data"
    overview = json.loads((data / "tutorials/jihwatutortutorials.json").read_text())
    for section in overview["sections"]:
        for chapter in section.get("chapters", []):
            for identifier in chapter["tutorials"]:
                route = overview["references"][identifier]["url"].lstrip("/")
                yield json.loads((data / (route + ".json")).read_text())


def package(archive, destination):
    # Later steps can replace an earlier version of the same Xcode file.
    sources = {}
    for lesson in lessons(archive):
        for section in lesson["sections"]:
            for task in section.get("tasks", []):
                for step in task["stepsSection"]:
                    if not step.get("code"):
                        continue
                    file = lesson["references"][step["code"]]
                    name = file["fileName"]
                    if Path(name).name != name or not name.endswith(".swift"):
                        raise ValueError(f"Unexpected Swift file: {name}")
                    sources[name] = ("\n".join(file["content"]).rstrip("\n") + "\n").encode()

    project = {"Sources/" + name: data for name, data in sources.items()}
    project["Info.plist"] = (ROOT / "Sources/JihwaTutor.docc/Resources/SourceCode/Info.plist").read_bytes()
    project["JihwaTutor.xcodeproj/project.pbxproj"] = (ROOT / "Scripts/TutorialProject/project.pbxproj").read_bytes()

    destination.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(destination, "w") as bundle:
        for name, data in sorted(project.items()):
            entry = ZipInfo("JihwaTutor/" + name)
            entry.external_attr = 0o100644 << 16
            bundle.writestr(entry, data, compress_type=ZIP_DEFLATED)


if __name__ == "__main__":
    package(Path(sys.argv[1]), Path(sys.argv[2]))
