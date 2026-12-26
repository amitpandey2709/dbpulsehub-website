title: Agentic AI
desc: The optional Agentic AI add-on lets nine specialists use a language model to investigate, with the model hosted by you or a provider, and controls over what leaves your network.

**Agentic AI** is an optional part of AtyaDB Control, included in the **Core + AI** and **Suite** plans. It lets a language model investigate findings and draft proposals. Without it, AtyaDB Control uses built-in rules and the same approval steps.

## What it changes

- **Nine specialists** can use the model (see [The specialists](control-specialists.html)). The others, and all of MongoDB, always use built-in rules.
- Answers look up **live evidence** from your databases rather than guessing.
- The approval, risk and rollback rules are unchanged — AI drafts, people still approve.

## Choosing a model

You choose the provider:

- A **hosted service**, using your own account with that provider, who bills you for usage.
- A model on **your own servers**, through Ollama, vLLM or a similar tool.

You enter the API key in the app; it is stored **encrypted at rest**. An admin can switch the add-on off at any time.

## What is sent

!!! warning "Know what leaves your network"
    With a hosted provider, issue details, query text and matching runbook passages leave your network. Literal **values are removed from query text first**, and you can stop query text being sent. You can also keep any runbook away from the AI. If you run the model on your own servers, nothing leaves them.

## Billing

Agentic AI usage with a hosted provider is billed by that provider, on your own account. The AtyaDB Control licence covers the feature; it does not cover model usage.
