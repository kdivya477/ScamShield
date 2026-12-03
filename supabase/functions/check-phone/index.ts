import { corsHeaders } from '../_shared/cors.ts'

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { phone } = await req.json()
    const input = String(phone ?? '').trim()

    if (!input) {
      return Response.json(
        { success: false, message: 'Phone number is required' },
        { status: 400, headers: corsHeaders },
      )
    }

    const cleanedPhone = input.replace(/[ \-()]/g, '')
    let numberWithoutPlus = cleanedPhone

    if (numberWithoutPlus.startsWith('+')) {
      numberWithoutPlus = numberWithoutPlus.substring(1)
    }

    let score = 0
    const reasons: string[] = []

    if (numberWithoutPlus.length < 10) {
      score += 30
      reasons.push('Phone number appears too short.')
    }

    if (numberWithoutPlus.length > 15) {
      score += 20
      reasons.push('Phone number appears unusually long.')
    }

    if (!/^\d+$/.test(numberWithoutPlus)) {
      score += 30
      reasons.push('Phone number contains invalid characters.')
    }

    if (cleanedPhone.includes('0000')) {
      score += 15
      reasons.push('Phone number contains a suspicious repeated pattern.')
    }

    if (cleanedPhone.includes('1234')) {
      score += 10
      reasons.push('Phone number contains a commonly used sequential pattern.')
    }

    score = Math.min(score, 100)

    const level = score >= 60
      ? 'HIGH RISK'
      : score >= 30
      ? 'MEDIUM RISK'
      : 'LOW RISK'

    return Response.json({
      success: true,
      message: 'Phone number analysis completed',
      data: {
        phone: input,
        score,
        risk_score: score,
        level,
        risk_level: level,
        reasons,
      },
    }, { headers: corsHeaders })
  } catch {
    return Response.json(
      { success: false, message: 'Phone number analysis failed' },
      { status: 500, headers: corsHeaders },
    )
  }
})
