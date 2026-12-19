import argparse
import importlib.machinery
import importlib.util
import io
import json
import socket
import unittest
from contextlib import redirect_stderr, redirect_stdout
from datetime import datetime
from pathlib import Path
from unittest import mock

HERE = Path(__file__).resolve().parent
# Installed as /usr/local/bin/oev in the image; the repo keeps it in bin/.
for candidate in (HERE.parent / "bin" / "oev", Path("/usr/local/bin/oev")):
    if candidate.exists():
        OEV_PATH = candidate
        break
loader = importlib.machinery.SourceFileLoader("oev", str(OEV_PATH))
spec = importlib.util.spec_from_loader("oev", loader)
oev = importlib.util.module_from_spec(spec)
loader.exec_module(oev)

FIXTURE = json.loads((HERE / "fixtures" / "oev_zh_bern.json").read_text())


def ns(**kw) -> argparse.Namespace:
    base = dict(von="Zürich HB", nach="Bern", ab=None, an=None, via=None, n=3, json=False)
    base.update(kw)
    return argparse.Namespace(**base)


class ParseTest(unittest.TestCase):
    def test_fields(self):
        conns = oev.parse(FIXTURE)
        self.assertEqual(len(conns), 3)
        c = conns[0]
        self.assertEqual(c["von"], "Zürich HB")
        self.assertEqual(c["nach"], "Bern")
        self.assertRegex(c["ab"], r"^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d[+-]\d\d:\d\d$")
        self.assertRegex(c["an"], r"[+-]\d\d:\d\d$")
        self.assertTrue(c["gleis_ab"])
        self.assertTrue(c["gleis_an"])
        self.assertTrue(c["link"].startswith("https://www.sbb.ch/de?von=Z%C3%BCrich%20HB"))

    def test_transfers_and_duration(self):
        for raw, c in zip(FIXTURE["connections"], oev.parse(FIXTURE)):
            self.assertEqual(c["umstiege"], raw["transfers"])
            h, m = raw["duration"].split("d")[1].split(":")[:2]
            self.assertEqual(c["dauer_min"], int(h) * 60 + int(m))
            self.assertGreaterEqual(len(c["abschnitte"]), 1)
            self.assertIn("linie", c["abschnitte"][0])


class FmtTest(unittest.TestCase):
    def test_line_format(self):
        conn = {
            "ab": "2027-01-14T07:32:00+01:00", "an": "2027-01-14T08:28:00+01:00",
            "von": "Zürich HB", "nach": "Bern", "gleis_ab": "31", "gleis_an": "7",
            "dauer_min": 56, "umstiege": 0, "link": "",
            "abschnitte": [{"linie": "IC 1", "von": "Zürich HB", "nach": "Bern",
                            "ab": "2027-01-14T07:32:00+01:00", "an": "2027-01-14T08:28:00+01:00", "gleis_ab": "31"}],
        }
        self.assertEqual(
            oev.fmt([conn]),
            "07:32 Zürich HB (Gl. 31) → 08:28 Bern (Gl. 7) · 0:56 · 0 Umstiege · IC 1",
        )

    def test_transfer_sections_indented(self):
        conn = oev.parse(FIXTURE)[0]
        conn = dict(conn, umstiege=1, abschnitte=conn["abschnitte"] * 2)
        lines = oev.fmt([conn]).splitlines()
        self.assertEqual(len(lines), 3)
        self.assertTrue(lines[1].startswith("    "))


class BuildUrlTest(unittest.TestCase):
    def test_default(self):
        url = oev.build_url(ns())
        self.assertIn("from=Z%C3%BCrich%20HB", url)
        self.assertIn("to=Bern", url)
        self.assertIn("limit=3", url)
        self.assertNotIn("isArrivalTime", url)

    def test_arrival(self):
        url = oev.build_url(ns(an=datetime(2027, 1, 14, 14, 0)))
        self.assertIn("isArrivalTime=1", url)
        self.assertIn("date=2027-01-14", url)
        self.assertIn("time=14%3A00", url)

    def test_departure(self):
        url = oev.build_url(ns(ab=datetime(2027, 1, 14, 7, 30)))
        self.assertNotIn("isArrivalTime", url)
        self.assertIn("date=2027-01-14", url)


class MainTest(unittest.TestCase):
    def run_main(self, argv):
        out, err = io.StringIO(), io.StringIO()
        with redirect_stdout(out), redirect_stderr(err):
            code = oev.main(argv)
        return code, out.getvalue(), err.getvalue()

    def test_success_text_and_json(self):
        resp = mock.MagicMock()
        resp.status = 200
        resp.__enter__.return_value = io.BytesIO(json.dumps(FIXTURE).encode())
        resp.__enter__.return_value.status = 200
        with mock.patch("urllib.request.urlopen", return_value=resp):
            code, out, _ = self.run_main(["Zürich HB", "Bern", "--an", "2027-01-14T14:00"])
            self.assertEqual(code, 0)
            self.assertLessEqual(len([l for l in out.splitlines() if not l.startswith(" ")]), 3)
            self.assertIn("→", out)
        resp.__enter__.return_value = io.BytesIO(json.dumps(FIXTURE).encode())
        resp.__enter__.return_value.status = 200
        with mock.patch("urllib.request.urlopen", return_value=resp):
            code, out, _ = self.run_main(["Zürich HB", "Bern", "--json", "-n", "2"])
            self.assertEqual(code, 0)
            self.assertEqual(len(json.loads(out)), 2)

    def test_timeout(self):
        with mock.patch("urllib.request.urlopen", side_effect=socket.timeout("timed out")):
            code, out, err = self.run_main(["Zürich HB", "Bern"])
        self.assertEqual(code, 1)
        self.assertEqual(out, "")
        self.assertEqual(len(err.strip().splitlines()), 1)

    def test_no_network(self):
        import urllib.error
        with mock.patch("urllib.request.urlopen", side_effect=urllib.error.URLError("no route")):
            code, _, err = self.run_main(["Zürich HB", "Bern"])
        self.assertEqual(code, 1)
        self.assertEqual(len(err.strip().splitlines()), 1)

    def test_empty_list(self):
        resp = mock.MagicMock()
        resp.__enter__.return_value = io.BytesIO(b'{"connections": []}')
        resp.__enter__.return_value.status = 200
        with mock.patch("urllib.request.urlopen", return_value=resp):
            code, _, err = self.run_main(["A", "B"])
        self.assertEqual(code, 1)
        self.assertEqual(len(err.strip().splitlines()), 1)


if __name__ == "__main__":
    unittest.main()
