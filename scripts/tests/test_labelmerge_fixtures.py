import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from check_fixture_manifest import ROOT, validate_labelmerge


class LabelMergeFixtureTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.directory = self.root / 'Fixtures/labelmerge'
        shutil.copytree(ROOT / 'Fixtures/labelmerge', self.directory)

    def edit(self, change):
        path = self.directory / 'manifest.json'
        manifest = json.loads(path.read_text())
        change(manifest)
        path.write_text(json.dumps(manifest))

    def refused(self, message):
        with self.assertRaisesRegex(ValueError, message):
            validate_labelmerge(self.root)

    def test_committed_fixtures(self):
        self.assertEqual(validate_labelmerge(), (6, 13))
        self.assertEqual(validate_labelmerge(self.root), (6, 13))

    def test_changed_bytes_are_refused(self):
        path = self.directory / 'letter-proof-4x6.pdf'
        data = bytearray(path.read_bytes())
        data[200] ^= 1
        path.write_bytes(data)
        self.refused('content differs')

    def test_an_unlisted_file_is_refused(self):
        (self.directory / 'real-label.pdf').write_bytes(b'%PDF-1.7\n%%EOF\n')
        self.refused('directory and manifest disagree')

    def test_an_abbreviated_source_commit_is_refused(self):
        self.edit(lambda m: m['source'].update(commit=m['source']['commit'][:7]))
        self.refused('source commit is not recorded')

    def test_a_path_outside_the_directory_is_refused(self):
        self.edit(lambda m: m['fixtures'][0].update(path='Fixtures/labelmerge/../generated/letter-one.pdf'))
        self.refused('Duplicate/escaping')

    def test_a_label_outside_its_page_is_refused(self):
        self.edit(lambda m: m['fixtures'][1]['labels'].__setitem__(0, [162, 361, 288, 432]))
        self.refused('outside its page')


if __name__ == '__main__':
    unittest.main()
