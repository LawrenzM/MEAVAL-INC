const titles={overview:'Good morning, Mia!',schedule:'Feeding schedule',history:'Feeding history',alerts:'Alerts'};
document.querySelectorAll('[data-page]').forEach(control=>control.addEventListener('click',()=>{const id=control.dataset.page;document.querySelectorAll('.page').forEach(page=>page.classList.toggle('visible',page.id===id));document.querySelectorAll('nav button').forEach(button=>button.classList.toggle('active',button.dataset.page===id));document.querySelector('#pageTitle').textContent=titles[id];window.scrollTo({top:0,behavior:'smooth'});}));
document.querySelector('.feed-now').addEventListener('click', event => {
  event.currentTarget.textContent = '✓ Feeding sent';
  event.currentTarget.disabled = true;
});

// Dashboard data is loaded from Supabase when config.js contains public project values.
// Static demo content remains visible until a project is configured.
const config = window.PETMATE_CONFIG || {};
if (config.supabaseUrl && config.supabaseAnonKey) {
  fetch(`${config.supabaseUrl}/rest/v1/devices?select=name,status,last_seen&limit=1`, {
    headers: { apikey: config.supabaseAnonKey, Authorization: `Bearer ${config.supabaseAnonKey}` },
  }).then(response => response.ok ? response.json() : Promise.reject(response.status))
    .then(devices => { if (devices[0]?.status === 'online') document.querySelector('.brand-copy p').textContent = `Bailey's feeder · Online · last seen ${new Date(devices[0].last_seen).toLocaleTimeString()}`; })
    .catch(() => console.info('PetMate: Supabase is not configured or is unavailable.'));
}
