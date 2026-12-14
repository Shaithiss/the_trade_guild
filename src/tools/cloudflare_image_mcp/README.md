# Cloudflare image generation for The Trade Guild

This local MCP server gives Copilot one `generate_asset` tool. It sends a prompt to Cloudflare
Workers AI using FLUX.1 Schnell and writes the returned JPEG under `assets/`. It does not generate
an image until Copilot explicitly calls the tool.

## Setup

1. Install Python 3.10 or later.
2. Install the MCP dependency from the workspace root:

   ```powershell
   python -m pip install --user -r tools/cloudflare_image_mcp/requirements.txt
   ```

3. Keep `CLOUDFLARE_ACCOUNT_ID` and `CLOUDFLARE_API_TOKEN` in the ignored local `.env` file.
   Never put their values in `.mcp.json`, prompts, source files, or Git.
4. In VS Code, select the Copilot harness and enable the workspace-root MCP configuration if
   prompted. The server is declared in `.mcp.json`.
5. Use **MCP: List Servers** or the Copilot tools menu to confirm that
   `theTradeGuildImageGenerator` exposes `generate_asset`.

The tool only accepts `.jpg` or `.jpeg` paths beneath `assets/`, refuses to overwrite an existing
file, and allows one image request per call. Keep prompts free of secrets; the prompt is sent to
Cloudflare. The returned JPEG is opaque, not a transparent production sprite.
