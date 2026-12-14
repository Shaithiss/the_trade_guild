from __future__ import annotations

import base64
import binascii
import json
import os
import urllib.error
import urllib.request
from pathlib import Path
from typing import Optional

from mcp.server.fastmcp import FastMCP

PROJECT_ROOT = Path(__file__).resolve().parents[2]
ASSET_ROOT = PROJECT_ROOT / "assets"
MODEL_ID = "@cf/black-forest-labs/flux-1-schnell"
MAX_PROMPT_LENGTH = 2048
STYLE_GUIDE = (
    "Original The Trade Guild game artwork. Dark, realistic, hand-painted fantasy comic style; "
    "detailed painterly brushwork, dramatic chiaroscuro, deep shadows, selective highlights, "
    "weathered medieval materials, muted charcoal, brown, leather, parchment, olive, crimson, "
    "antique gold and cold grey palette. Keep silhouettes readable. No text, labels, watermark, "
    "or copied existing characters or artwork."
)

mcp = FastMCP("the-trade-guild-image-generator")


def build_prompt(asset_description: str) -> str:
    description = asset_description.strip()
    if not description:
        raise ValueError("Asset description must not be empty.")
    if len(description) > MAX_PROMPT_LENGTH:
        raise ValueError(f"Asset description must not exceed {MAX_PROMPT_LENGTH} characters.")

    prompt = f"{STYLE_GUIDE}\nAsset brief: {description}"
    if len(prompt) > MAX_PROMPT_LENGTH:
        raise ValueError(
            "The asset description is too long after adding The Trade Guild art direction."
        )
    return prompt


def resolve_output_path(relative_path: str, asset_root: Path = ASSET_ROOT) -> Path:
    supplied_path = Path(relative_path)
    if supplied_path.is_absolute():
        raise ValueError("output_path must be relative to the assets directory.")
    if supplied_path.suffix.lower() not in {".jpg", ".jpeg"}:
        raise ValueError("Cloudflare FLUX.1 Schnell outputs JPEG; use a .jpg or .jpeg path.")

    resolved_root = asset_root.resolve()
    resolved_path = (resolved_root / supplied_path).resolve()
    try:
        resolved_path.relative_to(resolved_root)
    except ValueError:
        raise ValueError("output_path must stay inside the assets directory.") from None
    if resolved_path.exists():
        raise FileExistsError("The output file already exists; choose a new path.")
    return resolved_path


def _read_credentials() -> tuple[str, str]:
    values = {
        "CLOUDFLARE_ACCOUNT_ID": os.environ.get("CLOUDFLARE_ACCOUNT_ID", ""),
        "CLOUDFLARE_API_TOKEN": os.environ.get("CLOUDFLARE_API_TOKEN", ""),
    }
    env_file = PROJECT_ROOT / ".env"
    if env_file.is_file():
        for raw_line in env_file.read_text(encoding="utf-8-sig").splitlines():
            line = raw_line.strip()
            if not line or line.startswith("#"):
                continue
            if line.startswith("export "):
                line = line[len("export ") :].lstrip()
            name, separator, value = line.partition("=")
            name = name.strip()
            if not separator or name not in values or values[name]:
                continue
            value = value.strip()
            if len(value) >= 2 and value[0] == value[-1] and value[0] in {"'", '"'}:
                value = value[1:-1]
            values[name] = value

    missing = [name for name, value in values.items() if not value.strip()]
    if missing:
        raise RuntimeError("Missing required Cloudflare setting(s): " + ", ".join(missing))
    return values["CLOUDFLARE_ACCOUNT_ID"], values["CLOUDFLARE_API_TOKEN"]


@mcp.tool()
def generate_asset(
    asset_description: str,
    output_path: str,
    steps: int = 4,
    seed: Optional[int] = None,
) -> str:
    """Generate one The Trade Guild concept image and save it under assets/ as an opaque JPEG."""
    if isinstance(steps, bool) or not isinstance(steps, int) or not 1 <= steps <= 8:
        raise ValueError("steps must be an integer from 1 to 8.")
    if seed is not None and (
        isinstance(seed, bool) or not isinstance(seed, int) or seed < 0
    ):
        raise ValueError("seed must be a non-negative integer.")

    prompt = build_prompt(asset_description)
    target_path = resolve_output_path(output_path)
    account_id, api_token = _read_credentials()

    body: dict[str, object] = {"prompt": prompt, "steps": steps}
    if seed is not None:
        body["seed"] = seed
    request = urllib.request.Request(
        (
            "https://api.cloudflare.com/client/v4/accounts/"
            f"{account_id}/ai/run/{MODEL_ID}"
        ),
        data=json.dumps(body).encode("utf-8"),
        headers={
            "Authorization": f"Bearer {api_token}",
            "Content-Type": "application/json",
            "Accept": "application/json",
        },
        method="POST",
    )

    try:
        with urllib.request.urlopen(request, timeout=120) as response:
            result = json.loads(response.read())
    except urllib.error.HTTPError as error:
        raise RuntimeError(
            f"Cloudflare Workers AI returned HTTP {error.code}; check token permissions and quota."
        ) from None
    except urllib.error.URLError as error:
        raise RuntimeError("Could not reach Cloudflare Workers AI.") from error
    except json.JSONDecodeError as error:
        raise RuntimeError("Cloudflare Workers AI returned an invalid JSON response.") from error

    if not isinstance(result, dict):
        raise RuntimeError("Cloudflare Workers AI returned an unexpected response.")
    if not result.get("success"):
        error_codes = [
            str(item.get("code"))
            for item in result.get("errors", [])
            if isinstance(item, dict) and item.get("code") is not None
        ]
        detail = ", ".join(error_codes) if error_codes else "no error code provided"
        raise RuntimeError(f"Cloudflare Workers AI rejected the request ({detail}).")

    response_result = result.get("result")
    if not isinstance(response_result, dict):
        raise RuntimeError("Cloudflare Workers AI returned an unexpected image response.")
    image = response_result.get("image")
    if not isinstance(image, str) or not image:
        raise RuntimeError("Cloudflare Workers AI did not return an image.")
    try:
        image_bytes = base64.b64decode(image, validate=True)
    except binascii.Error as error:
        raise RuntimeError("Cloudflare Workers AI returned invalid image data.") from error

    target_path.parent.mkdir(parents=True, exist_ok=True)
    with target_path.open("xb") as output_file:
        output_file.write(image_bytes)
    return (
        f"Generated {target_path.relative_to(PROJECT_ROOT).as_posix()} with {MODEL_ID}. "
        "The JPEG has an opaque background; remove the background before using it as a sprite."
    )


if __name__ == "__main__":
    mcp.run(transport="stdio")
