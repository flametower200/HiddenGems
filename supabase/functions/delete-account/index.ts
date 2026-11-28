// =====================================================================
// HIDDENGEMS — Edge Function: delete-account
// Deploy: supabase functions deploy delete-account
// Richiede le variabili d'ambiente SUPABASE_URL e SUPABASE_SERVICE_ROLE_KEY
// (già disponibili di default nell'ambiente delle Edge Functions Supabase).
// =====================================================================
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response(null, { status: 204 });
  }
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Metodo non consentito' }), {
      status: 405,
      headers: { 'Content-Type': 'application/json', Allow: 'POST' },
    });
  }

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      return new Response(JSON.stringify({ error: 'Non autenticato' }), { status: 401 });
    }

    // Client "anon" per verificare CHI sta chiamando, a partire dal suo token
    const supabaseAuth = createClient(
      Deno.env.get('SUPABASE_URL'),
      Deno.env.get('SUPABASE_ANON_KEY'),
      { global: { headers: { Authorization: authHeader } } }
    );
    const { data: { user }, error: userError } = await supabaseAuth.auth.getUser();
    if (userError || !user) {
      return new Response(JSON.stringify({ error: 'Utente non valido' }), { status: 401 });
    }

    // Client con service-role key: unico modo per cancellare da Auth
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL'),
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')
    );

    const { data: posts, error: postsError } = await supabaseAdmin
      .from('feed_posts')
      .select('storage_key')
      .eq('autore_id', user.id);
    if (postsError) throw postsError;

    const cloudName = Deno.env.get('CLOUDINARY_CLOUD_NAME');
    const apiKey = Deno.env.get('CLOUDINARY_API_KEY');
    const apiSecret = Deno.env.get('CLOUDINARY_API_SECRET');
    const cleanupErrors: string[] = [];
    const videoPublicIds = (posts ?? [])
      .map((post) => post.storage_key)
      .filter((publicId): publicId is string => (
        typeof publicId === 'string'
        && publicId.startsWith(`hiddengems-feed/giocatore-${user.id}/`)
      ));

    if (videoPublicIds.length > 0) {
      if (!cloudName || !apiKey || !apiSecret) {
        cleanupErrors.push('Configurazione Cloudinary incompleta; i video non sono stati eliminati.');
      } else {
        for (const publicId of videoPublicIds) {
          try {
            const timestamp = Math.floor(Date.now() / 1000).toString();
            const paramsToSign = `invalidate=true&public_id=${publicId}&timestamp=${timestamp}`;
            const signatureBytes = await crypto.subtle.digest(
              'SHA-1',
              new TextEncoder().encode(`${paramsToSign}${apiSecret}`)
            );
            const signature = Array.from(new Uint8Array(signatureBytes))
              .map((byte) => byte.toString(16).padStart(2, '0'))
              .join('');
            const body = new URLSearchParams({
              api_key: apiKey,
              invalidate: 'true',
              public_id: publicId,
              signature,
              timestamp,
            });
            const response = await fetch(
              `https://api.cloudinary.com/v1_1/${encodeURIComponent(cloudName)}/video/destroy`,
              {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body,
              }
            );
            const result = await response.json();
            if (!response.ok || !['ok', 'not found'].includes(result.result)) {
              cleanupErrors.push(`Cloudinary video ${publicId}: ${result.error?.message || `HTTP ${response.status}`}`);
            }
          } catch (error) {
            cleanupErrors.push(`Cloudinary video ${publicId}: ${error instanceof Error ? error.message : 'errore sconosciuto'}`);
          }
        }
      }
    }

    const avatarPaths: string[] = [];
    for (let offset = 0; ; offset += 1000) {
      const { data: avatarFiles, error: avatarListError } = await supabaseAdmin.storage
        .from('avatars')
        .list(user.id, { limit: 1000, offset });
      if (avatarListError) {
        cleanupErrors.push(`Avatar listing: ${avatarListError.message}`);
        break;
      }
      avatarPaths.push(...(avatarFiles ?? []).map((file) => `${user.id}/${file.name}`));
      if (!avatarFiles || avatarFiles.length < 1000) break;
    }

    if (avatarPaths.length) {
      const { error: avatarRemoveError } = await supabaseAdmin.storage
        .from('avatars')
        .remove(avatarPaths);
      if (avatarRemoveError) cleanupErrors.push(`Avatar removal: ${avatarRemoveError.message}`);
    }

    if (cleanupErrors.length) {
      return new Response(JSON.stringify({
        error: 'Impossibile completare la cancellazione dei contenuti.',
        details: cleanupErrors,
      }), {
        status: 502,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const { error: deleteError } = await supabaseAdmin.auth.admin.deleteUser(user.id);
    if (deleteError) throw deleteError;

    return new Response(JSON.stringify({ success: true }), {
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (err) {
    return new Response(JSON.stringify({ error: err.message }), { status: 500 });
  }
});
