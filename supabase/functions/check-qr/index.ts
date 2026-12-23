import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2"

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders })

  try {
    const { url } = await req.json()
    if (!url) return new Response(JSON.stringify({ error: 'No URL provided' }), { status: 400 })

    const domain = new URL(url).hostname.toLowerCase();

    // 1. REGLA DE ORO: Bloqueo de archivos ejecutables sospechosos
    const dangerousFiles = ['.exe', '.msi', '.apk', '.bat', '.scr'];
    if (dangerousFiles.some(ext => url.toLowerCase().endsWith(ext))) {
      // Permitimos solo si el dominio es de total confianza (ej. Microsoft o Google)
      const trusted = ['microsoft.com', 'google.com', 'github.com', 'apple.com'];
      if (!trusted.some(t => domain === t || domain.endsWith('.' + t))) {
        return new Response(JSON.stringify({
          url_original: url,
          status: 'malicious',
          threat_type: 'Suspicious Executable File'
        }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
      }
    }

    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // 2. BUSCAR EN CACHÉ (Base de Datos)
    const { data: cache } = await supabaseClient.from('url_scans').select('*').eq('url_original', url).single()
    if (cache) return new Response(JSON.stringify(cache), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } })

    // 3. CONSULTA A URLHAUS (URL EXACTA)
    // Si URLhaus falla se lanza un error: la app se queda con el veredicto local y no se guarda un falso "safe"
    const urlhaus = async (path: string, body: Record<string, string>) => {
      const res = await fetch(`https://urlhaus-api.abuse.ch/v1/${path}/`, {
        method: 'POST',
        headers: { 'Auth-Key': Deno.env.get('URLHAUS_AUTH_KEY') ?? '' },
        body: new URLSearchParams(body),
      })
      if (!res.ok) throw new Error(`URLhaus HTTP ${res.status}`)
      return await res.json()
    }
    const dataUrl = await urlhaus('url', { url })

    let isMalicious = dataUrl.query_status === 'ok' && dataUrl.url_status === 'online';
    let threatType = dataUrl.threat || 'none';

    // 4. CONSULTA POR DOMINIO (Si la URL exacta no dio resultados)
    if (!isMalicious) {
      const dataDomain = await urlhaus('host', { host: domain });
      const lists = dataDomain.blacklists ?? {};
      const badDomain = ['spammer_domain', 'phishing_domain', 'botnet_cc_domain'];

      if (dataDomain.query_status === 'ok' && (lists.surbl === 'listed' || badDomain.includes(lists.spamhaus_dbl))) {
        isMalicious = true;
        threatType = `Domain Blacklisted (${dataDomain.url_count} threats)`;
      }
    }

    const result = {
      url_original: url,
      status: isMalicious ? 'malicious' : 'safe',
      threat_type: isMalicious ? threatType : 'none'
    }

    // 5. GUARDAR EN DB
    await supabaseClient.from('url_scans').insert([result])

    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 200
    })

  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), { 
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 500 
    })
  }
})