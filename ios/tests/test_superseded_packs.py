"""A pack may list earlier packs it supersedes (ReviewedCatalog.json, "supersedes"). The app then moves progress
recorded under an earlier pack to the new one (LearningStore.adoptSupersedingPack). That is only sound when the new
pack changes nothing but explanatory wording, so this test requires, for every listed earlier pack:

- an archived copy in tests/fixtures/superseded-packs/ whose SHA-256 and content_version match the list entry;
- the same items, item IDs, answer keys, option IDs and labels, pools, units, skills, ordering, feedback IDs,
  screens and every other field, byte for byte, except the wording fields in TEXT_PATHS and content_version.
"""
import hashlib, json, pathlib, re, unittest

IOS = pathlib.Path(__file__).resolve().parents[1]
RESOURCES = IOS / "AyaIlmu/Resources/ReviewedMath"
ARCHIVE = IOS / "tests/fixtures/superseded-packs"

# Paths (in the pack JSON) whose text may be reworded. Keys and structure under them must still match.
TEXT_PATHS = [re.compile(p) for p in (
    r"^/prompts/[^/]+/(id|en)$",
    r"^/feedback/[^/]+/(id|en)$",
    r"^/screens/\d+/title/(id|en)$",
    r"^/screens/\d+/body/\d+/(id|en)$",
    r"^/readings/.*$",
    r"^/items/\d+/help_lines/\d+/meaning/(id|en)$",
    r"^/items/\d+/model_answer/(id|en)$",
    r"^/units/\d+/title/(id|en)$",
    r"^/meta/title/(id|en)$",
    r"^/note$",
)]
VERSION_PATHS = re.compile(r"^(/meta|/items/\d+)/content_version$")


def disallowed_changes(old, new, path=""):
    """Paths where `new` differs from `old` outside the reword-only fields."""
    if VERSION_PATHS.match(path) or any(p.match(path) for p in TEXT_PATHS):
        return [] if isinstance(old, str) and isinstance(new, str) else [path]
    if type(old) is not type(new):
        return [path]
    if isinstance(old, dict):
        if set(old) != set(new):
            return [path + " (keys)"]
        return [d for k in sorted(old) for d in disallowed_changes(old[k], new[k], f"{path}/{k}")]
    if isinstance(old, list):
        if len(old) != len(new):
            return [path + " (length)"]
        return [d for i, (a, b) in enumerate(zip(old, new)) for d in disallowed_changes(a, b, f"{path}/{i}")]
    return [] if old == new else [path]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


class SupersededPackTests(unittest.TestCase):
    def setUp(self):
        self.catalog = json.loads((RESOURCES / "ReviewedCatalog.json").read_text())
        self.bundled = {sha(p): p for p in RESOURCES.glob("*.json")}
        self.archived = {sha(p): p for p in ARCHIVE.glob("*.json")}

    def test_every_superseded_pack_differs_only_in_wording(self):
        listed = 0
        for pack in self.catalog["packs"]:
            current_path = self.bundled.get(pack["sha256"])
            self.assertIsNotNone(current_path, f"bundled pack {pack['sha256']} not found")
            current = json.loads(current_path.read_text())
            self.assertEqual(current["meta"]["content_version"], pack["content_version"])
            entries = pack.get("supersedes", [])
            self.assertEqual(len({(e["content_version"], e["sha256"]) for e in entries}), len(entries))
            for entry in entries:
                listed += 1
                self.assertEqual(set(entry), {"content_version", "sha256"})
                self.assertNotEqual(entry["sha256"], pack["sha256"])
                old_path = self.archived.get(entry["sha256"])
                self.assertIsNotNone(old_path, f"no archived copy of superseded pack {entry}")
                old = json.loads(old_path.read_text())
                self.assertEqual(old["meta"]["content_version"], entry["content_version"])
                self.assertEqual(old["meta"]["track"], pack["track"])
                self.assertEqual(disallowed_changes(old, current), [], f"{pack['content_version']} changes more than wording vs {entry['content_version']}")
        self.assertGreater(listed, 0, "expected the reviewed pack to list the pack it replaced")

    def test_checker_catches_content_changes_and_allows_wording(self):
        old = json.loads(next(iter(self.archived.values())).read_text())

        def changed(mutate):
            new = json.loads(json.dumps(old)); mutate(new); return disallowed_changes(old, new)

        choose = next(i for i, item in enumerate(old["items"]) if item["type"] == "choose")
        number = next(i for i, item in enumerate(old["items"]) if item["type"] == "number_input")
        # Content: answer keys, option labels, scheduling inputs, item set, feedback ids.
        self.assertTrue(changed(lambda p: [o.pop("correct", None) for o in p["items"][choose]["options"]]))
        self.assertTrue(changed(lambda p: p["items"][choose]["options"][0]["text"].update(id="999")))
        self.assertTrue(changed(lambda p: p["items"][number]["numeric"].update(value=1)))
        self.assertTrue(changed(lambda p: p["items"][number].update(pool="REMED")))
        self.assertTrue(changed(lambda p: p["items"][number].update(skills=["other"])))
        self.assertTrue(changed(lambda p: p["items"].pop()))
        self.assertTrue(changed(lambda p: p["feedback"].update({"FB-NEW": {"id": "x", "en": "x"}})))
        self.assertTrue(changed(lambda p: p["prompts"].update({next(iter(p["prompts"])): "flattened"})))
        # Wording only.
        self.assertEqual(changed(lambda p: p["prompts"][next(iter(p["prompts"]))].update(id="Teks baru")), [])
        self.assertEqual(changed(lambda p: p["feedback"][next(iter(p["feedback"]))].update(en="New text")), [])
        self.assertEqual(changed(lambda p: p["meta"].update(content_version="x-0.9")), [])


if __name__ == "__main__":
    unittest.main()
