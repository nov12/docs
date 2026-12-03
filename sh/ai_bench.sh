#!/usr/bin/env bash
# AI API network benchmark; no credentials, no inference.
export LC_ALL=C
command -v curl >/dev/null || { echo 'Please install curl first.'; exit 1; }
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then G=$'\033[32m'; Y=$'\033[33m'; R=$'\033[31m'; C=$'\033[36m'; N=$'\033[0m'; else G= Y= R= C= N=; fi
signal() {
 local level
 level=$(awk -v v="$1" 'BEGIN {print (v<0?0:v<100?5:v<200?4:v<400?3:v<800?2:1)}')
case "$level" in
    5) printf '\033[92m▂▄▅▆▇\033[0m' ;;
    4) printf '\033[32m▂▄▅▆\033[90m▇\033[0m' ;;
    3) printf '\033[33m▂▄▅\033[90m▆▇\033[0m' ;;
    2) printf '\033[38;5;208m▂▄\033[90m▅▆▇\033[0m' ;;
    1) printf '\033[31m▂\033[90m▄▅▆▇\033[0m' ;;
    0) printf '\033[90m▂▄▅▆▇\033[0m' ;;
esac
}
extra=(); [ "${1:-}" = '--direct' ] && extra=(--noproxy '*')
rows=$(mktemp) || exit 1
trap 'rm -f "$rows"' EXIT
trap 'exit 130' INT TERM
count=0; ok=0; last=''
printf '%s\n' '============================================================' ' AI API Bench v1.6 | Global network latency | ms' ' No API key / No inference / No report files' '============================================================'
printf 'Signal %-23s %7s %7s %7s %7s %7s %5s\n' Provider DNS TCP TLS TTFB Total HTTP
while IFS='|' read -r region name url; do
 [ -n "$url" ] || continue
 if [ "$region" != "$last" ]; then printf '\n%s--- %s ---%s\n' "$C" "$region" "$N"; last=$region; fi
 count=$((count+1))
 out=$(curl -q -s -o /dev/null --connect-timeout 5 --max-time 10 "${extra[@]}" -w '%{time_namelookup} %{time_connect} %{time_appconnect} %{time_starttransfer} %{time_total} %{http_code}' "$url"); rc=$?
 read -r dns tcp tls first total code <<< "$out"
 if [ "$rc" -eq 0 ] && [ "${code:-000}" != 000 ]; then
 ok=$((ok+1)); color=$Y; case "$code" in 2*) color=$G;; esac
 vals=$(awk -v d="$dns" -v c="$tcp" -v a="$tls" -v f="$first" -v t="$total" 'BEGIN {printf "%7.1f %7.1f %7.1f %7.1f %7.1f",d*1000,(c-d)*1000,(a-c)*1000,f*1000,t*1000}')
 signal "$(awk -v f="$first" 'BEGIN {print f*1000}')"; printf '  %-23s %s %s%5s%s\n'  "$name" "$vals" "$color" "$code" "$N"
 awk -v f="$first" -v n="$name" -v c="$code" 'BEGIN {printf "%.3f\t%s\t%s\n",f*1000,n,c}' >> "$rows"
 else signal -1; printf '  %-23s %sFAILED (curl=%s HTTP=%s)%s\n' "$name" "$R" "$rc" "${code:-000}" "$N"; fi
done <<'APIS'
US|OpenAI|https://api.openai.com/v1/models
US|Anthropic|https://api.anthropic.com/v1/models
US|Google Gemini|https://generativelanguage.googleapis.com/v1beta/models
US|xAI|https://api.x.ai/v1/models
US|Groq|https://api.groq.com/openai/v1/models
US|Cerebras|https://api.cerebras.ai/v1/models
US|Together AI|https://api.together.xyz/v1/models
US|Fireworks AI|https://api.fireworks.ai/inference/v1/models
US|DeepInfra|https://api.deepinfra.com/v1/openai/models
US|SambaNova|https://api.sambanova.ai/v1/models
US|NVIDIA|https://integrate.api.nvidia.com/v1/models
US|Perplexity|https://api.perplexity.ai/
US|OpenRouter|https://openrouter.ai/api/v1/models
US|Hugging Face|https://router.huggingface.co/v1/models
US|Vercel AI Gateway|https://ai-gateway.vercel.sh/v1/models
US|Replicate|https://api.replicate.com/v1/models
US|Hyperbolic|https://api.hyperbolic.xyz/v1/models
US|DigitalOcean|https://inference.do-ai.run/v1/models
US|Poe|https://api.poe.com/v1/models
US|Venice|https://api.venice.ai/api/v1/models
US|AWS Bedrock US East|https://bedrock-runtime.us-east-1.amazonaws.com/
US|Vertex AI US Central|https://us-central1-aiplatform.googleapis.com/
CN|DeepSeek|https://api.deepseek.com/v1/models
CN|Qwen China|https://dashscope.aliyuncs.com/compatible-mode/v1/models
CN|Qwen Singapore|https://dashscope-intl.aliyuncs.com/compatible-mode/v1/models
CN|Qwen US|https://dashscope-us.aliyuncs.com/compatible-mode/v1/models
CN|Alibaba Bailian Coding|https://coding.dashscope.aliyuncs.com/v1/models
CN|Kimi China|https://api.moonshot.cn/v1/models
CN|Kimi Global|https://api.moonshot.ai/v1/models
CN|Zhipu GLM|https://open.bigmodel.cn/api/paas/v4/models
CN|Z.ai|https://api.z.ai/api/paas/v4/models
CN|SiliconFlow China|https://api.siliconflow.cn/v1/models
CN|SiliconFlow Global|https://api.siliconflow.com/v1/models
CN|Doubao|https://ark.cn-beijing.volces.com/api/v3/models
CN|MiniMax China|https://api.minimaxi.com/v1/models
CN|MiniMax Global|https://api.minimax.io/v1/models
CN|Baidu Qianfan|https://qianfan.baidubce.com/v2/models
CN|Tencent Hunyuan|https://api.hunyuan.cloud.tencent.com/v1/models
CN|Xiaomi MiMo|https://api.xiaomimimo.com/v1/models
CN|SenseNova|https://api.sensenova.cn/v1/llm/models
CN|StepFun|https://api.stepfun.com/v1/models
EU|Mistral AI|https://api.mistral.ai/v1/models
EU|Scaleway|https://api.scaleway.ai/v1/models
EU|Nebius|https://api.tokenfactory.nebius.com/v1/models
EU|OVHcloud|https://oai.endpoints.kepler.ai.cloud.ovh.net/v1/models
EU|IONOS|https://openai.inference.de-txl.ionos.com/v1/models
EU|STACKIT|https://api.openai-compat.model-serving.eu01.onstackit.cloud/v1/models
EU|Nscale|https://inference.api.nscale.com/v1/models
OTHER|Cohere|https://api.cohere.com/v1/models
OTHER|AI21 Labs|https://api.ai21.com/studio/v1/models
OTHER|Sarvam AI|https://api.sarvam.ai/
OTHER|OpenCode Zen|https://opencode.ai/zen/v1/models
OTHER|OpenCode Go|https://opencode.ai/zen/go/v1/models
OTHER|OpenKodo|https://api.openkodo.dev/v1/
OTHER|Command Code|https://api.commandcode.ai/provider/v1/models
OTHER|Novita|https://api.novita.ai/v3/openai/models
OTHER|Chutes|https://llm.chutes.ai/v1/models
OTHER|Featherless|https://api.featherless.ai/v1/models
APIS
printf '\n%s=== TTFB Top 10 (HTTP responses, not inference) ===%s\n' "$C" "$N"
sort -n "$rows" | head -n 10 | while IFS=$'\t' read -r ms name code; do signal "$ms"; printf '  %-23s %8.1f ms  HTTP %s\n' "$name" "$ms" "$code"; done
printf '\nHTTP completed: %s/%s | Failed: %s\n' "$ok" "$count" "$((count-ok))"
printf '%s\n' 'Signal: 5 <100ms | 4 <200ms | 3 <400ms | 2 <800ms | 1 >=800ms | 0 failed'
printf '%s\n' '401/403/404 count as HTTP responses, not API availability.' 'DNS/TCP/TLS are phase durations; TTFB/Total are cumulative.' 'Proxy/CDN and differing endpoints can affect comparisons.'
