# OpenClaw NightShift

Windows 11 companion package for running the bundled OpenClaw source build.

## One-click API setup

In the extracted package folder, double-click **ONE_CLICK_OPENCLAW.bat**. A small Windows window opens with a provider selector and a masked API-key field. Choose the provider, paste your key, and click Start OpenClaw. The launcher runs the bundled source bootstrap and then starts the Gateway and opens the dashboard.

Supported provider key environment mappings:
- Google Gemini: `GEMINI_API_KEY`
- Groq: `GROQ_API_KEY`
- OpenRouter: `OPENROUTER_API_KEY`
- OpenAI: `OPENAI_API_KEY`
- Anthropic: `ANTHROPIC_API_KEY`
- OmniRoute: `CUSTOM_API_KEY` (configured as the OpenClaw custom OpenAI-compatible provider ID `omniroute`)

The optional remember checkbox stores the key encrypted using Windows DPAPI for the current Windows account. The key is not included in the archive or source code and is not printed to logs. Uncheck it to use the key only for the current launch.

## OmniRoute setup

Install and start the separate [OmniRoute gateway](https://github.com/cheaper-inference/OmniRoute). In NightShift's provider selector, choose **OmniRoute**. The default API base URL is `http://127.0.0.1:20128/v1`; change it if your gateway runs elsewhere. The default model ID is `auto`, which asks OmniRoute to route requests. You can enter a specific model ID instead.

NightShift registers this endpoint with OpenClaw using the custom OpenAI-compatible provider flow. The API key is supplied to onboarding through the process environment rather than a command-line argument. OpenClaw then stores the provider credential in its own credential configuration. The optional NightShift remember setting stores a DPAPI-encrypted copy so the launcher can prefill the provider form on that Windows account.

For screenshot-based gaming tasks, select an OmniRoute model that supports image input. The `auto` route's capabilities depend on the models connected to your OmniRoute instance.

## Package status

- Launcher provider integration: **OmniRoute added on the feature/omniroute-provider branch**.
- Version: **v4.0.2 launcher baseline**.
- ZIP integrity checked in the prior package record; no corrupt archive entries were reported there.
- Windows PowerShell execution, complete source compilation, live Gateway startup, and provider/model smoke tests still need to be run on a Windows 11 machine.

## Full ZIP release

The full ZIP is a large binary archive and is not stored in this repository's source history. The connected GitHub file tools can update text/source files but do not expose binary release-asset upload.

Do not describe this as a tested Windows installer until the Windows build and live Gateway checks have passed.
