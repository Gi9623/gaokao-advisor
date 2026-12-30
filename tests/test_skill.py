import json
import pathlib
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]


class SkillPackageTests(unittest.TestCase):
    def test_skill_frontmatter(self):
        text = (ROOT / "SKILL.md").read_text(encoding="utf-8")
        self.assertTrue(text.startswith("---\n"))
        header = text.split("---", 2)[1]
        self.assertIn("name: gaokao-advisor", header)
        self.assertIn("description:", header)

    def test_config(self):
        cfg = json.loads((ROOT / "config.json").read_text(encoding="utf-8"))
        self.assertIsInstance(cfg.get("current_year"), int)
        self.assertGreaterEqual(cfg["current_year"], 2024)
        self.assertIsInstance(cfg.get("recent_data_years"), list)
        self.assertTrue(cfg["recent_data_years"])
        self.assertIsInstance(cfg.get("reform_timeline"), dict)

    def test_sub_skills_exist(self):
        for name in ("adi-assessment", "province-score-line", "report-generator"):
            skill = ROOT / "skills" / name / "SKILL.md"
            self.assertTrue(skill.is_file(), skill)
            text = skill.read_text(encoding="utf-8")
            self.assertTrue(text.lstrip().startswith("---"), name)
            self.assertIn("name:", text[:500], name)

    def test_adi_data_files(self):
        folder = ROOT / "skills" / "adi-assessment"
        baseline = json.loads((folder / "baseline_adi.json").read_text(encoding="utf-8"))
        bank = json.loads((folder / "question_bank.json").read_text(encoding="utf-8"))
        self.assertTrue(baseline)
        self.assertTrue(bank)

    def test_readme_and_examples(self):
        self.assertIn("gaokao-advisor", (ROOT / "README.md").read_text(encoding="utf-8"))
        self.assertTrue((ROOT / "examples" / "demo-conversation.md").is_file())


if __name__ == "__main__":
    unittest.main()
