# OpenClaw NightShift

Windows 11 companion package for running the bundled OpenClaw source build.

## One-click API setup

In the extracted package folder, double-click **ONE_CLICK_OPENCLAW.bat**. A small Windows window opens with a provider selector and a masked API-key field. Choose the provider, paste your key, and click **Start OpenClaw**. The launcher runs the bundled source bootstrap and then starts the Gateway and opens the dashboard.

Supported provider key environment mappings:
- Google Gemini: `GEMINI_API_KEY`
- Groq: `GROQ_API_KEY`
- OpenRouter: `OPENROUTER_API_KEY`
- OpenAI: `OPENAI_API_KEY`
- Anthropic: `ANTHROPIC_API_KEY`

The optional remember checkbox stores the key encrypted using Windows DPAPI for the current Windows account. The key is not included in the archive or source code and is not printed to logs. Uncheck it to use the key only for the current launch.

## Package status

- Version: **v4.0.2**
- ZIP integrity checked; no corrupt archive entries.
- Windows PowerShell execution, complete source compilation, live Gateway startup, and provider/model smoke tests still need to be run on a Windows 11 machine.

## Full ZIP release

The full ZIP is a large binary archive and is not stored in this repository's source history. The connected GitHub file tools can update text/source files but do not expose binary release-asset upload.

Do not describe this as a tested Windows installer until the Windows build and live Gateway checks have passed.
