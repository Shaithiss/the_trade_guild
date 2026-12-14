import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(
    0,
    str(Path(__file__).resolve().parents[1] / "tools" / "cloudflare_image_mcp"),
)

from server import build_prompt, generate_asset, resolve_output_path


class CloudflareImageMcpTests(unittest.TestCase):
    def test_build_prompt_applies_project_style(self):
        prompt = build_prompt("A guard in side view, facing right.")
        self.assertIn("hand-painted fantasy comic style", prompt)
        self.assertIn("A guard in side view, facing right.", prompt)

    def test_build_prompt_rejects_descriptions_that_exceed_model_limit(self):
        with self.assertRaises(ValueError):
            build_prompt("guard " * 400)

    def test_output_path_must_be_a_new_jpeg_inside_assets(self):
        with tempfile.TemporaryDirectory() as temporary_directory:
            assets = Path(temporary_directory) / "assets"
            output = resolve_output_path("characters/guard.jpg", assets)
            self.assertEqual(output, assets / "characters" / "guard.jpg")

            with self.assertRaises(ValueError):
                resolve_output_path("../outside.jpg", assets)
            with self.assertRaises(ValueError):
                resolve_output_path("characters/guard.png", assets)

            output.parent.mkdir(parents=True)
            output.write_bytes(b"existing")
            with self.assertRaises(FileExistsError):
                resolve_output_path("characters/guard.jpg", assets)

    def test_generate_asset_rejects_invalid_steps_before_network_access(self):
        with self.assertRaises(ValueError):
            generate_asset("A guard", "characters/guard.jpg", steps=9)


if __name__ == "__main__":
    unittest.main()
