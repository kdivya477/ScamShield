import { corsHeaders } from '../_shared/cors.ts'

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { url } = await req.json()
    const input = String(url ?? '').trim()

    if (!input) {
      return Response.json(
        { success: false, message: 'Website URL is required' },
        { status: 400, headers: corsHeaders },
      )
    }

    let normalizedUrl = input.toLowerCase()

    if (!normalizedUrl.startsWith('http://') &&
        !normalizedUrl.startsWith('https://')) {
      normalizedUrl = 'https://' + normalizedUrl
    }

    let parsed: URL

    try {
      parsed = new URL(normalizedUrl)
      if (!['http:', 'https:'].includes(parsed.protocol) ||
          !parsed.hostname) throw new Error('Invalid URL')
    } catch {
      return Response.json(
        { success: false, message: 'Invalid website URL' },
        { status: 400, headers: corsHeaders },
      )
    }

    let score = 0
    const reasons: string[] = []

    if (!normalizedUrl.startsWith('https://')) {
      score += 20
      reasons.push('Website does not use HTTPS.')
    }

    const suspiciousWords = [
      'login', 'verify', 'account', 'secure', 'bank',
      'update', 'free', 'winner', 'prize', 'password',
    ]

    for (const word of suspiciousWords) {
      if (normalizedUrl.includes(word)) {
        score += 10
        reasons.push(`URL contains suspicious keyword: "${word}".`)
      }
    }

    if (normalizedUrl.length > 100) {
      score += 15
      reasons.push('URL is unusually long.')
    }

    const host = parsed.hostname.replace(/^\[|\]$/g, '')
    const isIPv4 = /^\d{1,3}(\.\d{1,3}){3}$/.test(host)
    const isIPv6 = host.includes(':')

    if (isIPv4 || isIPv6) {
      score += 25
      reasons.push('Website uses an IP address instead of a normal domain.')
    }

    if ((normalizedUrl.match(/-/g) || []).length >= 3) {
      score += 10
      reasons.push('URL contains many hyphens.')
    }

    if (normalizedUrl.includes('@')) {
      score += 20
      reasons.push('URL contains the @ symbol, which can hide the real destination.')
    }

    if (host.split('.').length - 1 >= 3) {
      score += 10
      reasons.push('Website uses multiple subdomains.')
    }

    score = Math.min(score, 100)

    const level = score >= 60
      ? 'HIGH RISK'
      : score >= 30
      ? 'MEDIUM RISK'
      : 'LOW RISK'

    return Response.json({
      success: true,
      message: 'Website analysis completed',
      data: {
        url: normalizedUrl,
        score,
        risk_score: score,
        level,
        risk_level: level,
        reasons,
      },
    }, { headers: corsHeaders })
  } catch {
    return Response.json(
      { success: false, message: 'Website analysis failed' },
      { status: 500, headers: corsHeaders },
    )
  }
})
