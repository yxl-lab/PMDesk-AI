# PMDesk AI model setup · 模型配置

## Connect a model

All core features run offline. Open **Settings & data → AI model** or click **Ask AI** in the editor. Pick a preset or enter a full OpenAI-compatible Chat Completions URL and a model ID supported by your provider.

| Provider | Endpoint | Model example |
| --- | --- | --- |
| [Ollama](https://docs.ollama.com/api/openai-compatibility) | `http://localhost:11434/v1/chat/completions` | `qwen3:8b` |
| [OpenAI](https://developers.openai.com/api/reference/resources/chat) | `https://api.openai.com/v1/chat/completions` | `gpt-5-mini` |
| [DeepSeek](https://api-docs.deepseek.com/) | `https://api.deepseek.com/chat/completions` | `deepseek-flash` |

1. For local inference, start Ollama and pick a model installed on your Mac. You can leave the key blank. To work offline, choose a downloaded model and verify your server does no cloud forwarding.
2. For a remote service, verify the HTTPS URL and enter its API key. No embedded credentials, redirects or query parameters are supported. Plain HTTP is allowed only for localhost, 127.0.0.1 or ::1.
3. Select the default output language. **Test connection** sends a single “Reply with OK.” prompt using the displayed settings. Your provider may bill you. **Save model** commits your changes.
4. In the assistant, load a task or type your own instructions. You can switch output language for a single draft. Remove any sensitive details from the notes, check the destination and choose **Send & generate**. The request includes the displayed language rule, instructions, edited notes and model ID. The assistant does not pull in other files. You can stop waiting for the reply, but this cannot recall a sent request.
5. Verify citations and numbers. Edit the result, copy or insert it and save your changes in the editor.

The active model, URL and language live in app preferences. API keys are stored separately in [macOS Keychain](https://developer.apple.com/documentation/security/using-the-keychain-to-manage-user-secrets), scoped to each full endpoint. Neither is included in workspace exports. Changing the endpoint clears a typed key. Leaving the field blank reuses the saved key for that endpoint. To delete an old key, enter the corresponding URL and select **Remove key**. The provider controls its own retention and billing. Check its policies before sending customer data.

If a request fails, check the URL, model access, local server, key and quota. A compatible endpoint must accept text messages with system and user roles and return non-streaming text in `choices[0].message.content`. PMDesk AI itself needs no server. Run `./scripts/test-ai.sh` to check the integration against a loopback fixture using Python 3 and Swift, without any provider account or Keychain access.

**Upgrading from Planstrand or Roadsprig?** PMDesk AI uses the same Keychain service, `Roadsprig AI`. Check the saved endpoint and model before sending your first request. Removing a key also affects the old app on this Mac.

## 使用自己的模型

日常工作无需联网。进入「设置与数据 → AI 模型」，或在编辑器中打开「产品助手」。可以点选上表中的预设，也可以自行填写兼容 Chat Completions 的完整接口地址和模型名称。

1. 想在本机处理访谈资料时，先启动 Ollama，填入已下载到这台 Mac 上的模型名称，密钥可留空。若有离线要求，请确认本机服务不会将请求转发到云端。
2. 使用云端模型时，核对 HTTPS 地址后再填写该服务的 API 密钥。地址不能包含账号、密码或查询参数，应用会拒绝重定向。仅 localhost、127.0.0.1 或 ::1 可使用 HTTP。
3. 选择默认输出语言。「测试连接」仅发送“Reply with OK.”，可能产生费用。点击「保存模型设置」后生效。
4. 在产品助手里载入评审、复盘等模板，也可直接改写指令。输出语言可单独切换。先删去素材中的敏感内容，确认目标接口后点击「发送并生成」。请求包含界面显示的语言规则、指令、编辑后的素材和模型名称。应用不会额外读取其他文件。停止请求无法撤回已发送的内容。
5. 核对引用和指标数据，再把生成稿复制或插入文档。回到编辑器后记得保存。

从主线或路芽升级后，PMDesk AI 继续使用原来的钥匙串服务 `Roadsprig AI`。首次发送前请核对接口与模型。移除密钥也会影响这台 Mac 上的旧版应用。

应用偏好设置记录当前接口、模型和输出语言。密钥按完整地址单独存入 macOS 钥匙串。工作区导出文件不包含这些配置和密钥。更改地址时会清空尚未保存的密钥，留空则沿用该地址已保存的密钥。若需删除旧密钥，请填回对应的接口地址，再点击「移除密钥」。发送前请了解服务商的计费方式和数据留存政策。

如连接失败，请核对地址、模型权限、本机服务状态、密钥和额度。自定义接口需支持 system 与 user 两种文本消息，并以非流式方式在 `choices[0].message.content` 中返回正文。运行 `./scripts/test-ai.sh` 可用 Python 3 和 Swift 在本机模拟请求，无需账号，也不会访问钥匙串。
