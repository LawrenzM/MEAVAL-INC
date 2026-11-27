import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

// ESP32 -> Supabase Edge Function. Keep the service key only in Edge Function secrets.
Deno.serve(async (request) => {
  if (request.method !== 'POST') return new Response('Method not allowed', { status: 405 });
  const payload = await request.json().catch(() => null);
  const deviceKey = request.headers.get('x-device-key');
  if (!payload?.device_id || !deviceKey) return Response.json({ error: 'Missing device credentials' }, { status: 400 });

  const admin = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);
  const { data: device } = await admin.from('devices').select('id').eq('id', payload.device_id).eq('device_key', deviceKey).maybeSingle();
  if (!device) return Response.json({ error: 'Unauthorized device' }, { status: 401 });

  const recordedAt = payload.recorded_at || new Date().toISOString();
  const { error } = await admin.from('sensor_readings').insert({ device_id: device.id, water_level: payload.water_level, food_level: payload.food_level, recorded_at: recordedAt });
  if (error) return Response.json({ error: error.message }, { status: 500 });
  await admin.from('devices').update({ status: 'online', last_seen: recordedAt }).eq('id', device.id);
  return Response.json({ ok: true });
});
