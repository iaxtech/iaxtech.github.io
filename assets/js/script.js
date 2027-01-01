const header = document.querySelector('.header');
window.addEventListener('scroll', () => header?.classList.toggle('scrolled', window.scrollY > 20));

const menuBtn = document.querySelector('.menu-toggle');
const nav = document.querySelector('.nav');
const setMenu = open => {
  nav.classList.toggle('open', open);
  menuBtn.setAttribute('aria-expanded', String(open));
  menuBtn.setAttribute('aria-label', open ? 'Fechar menu' : 'Abrir menu');
};
if (menuBtn && nav) {
  menuBtn.addEventListener('click', () => setMenu(!nav.classList.contains('open')));
  nav.querySelectorAll('a').forEach(a => a.addEventListener('click', () => setMenu(false)));
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape' && nav.classList.contains('open')) {
      setMenu(false);
      menuBtn.focus();
    }
  });
}

const observer = new IntersectionObserver(entries => {
  entries.forEach(entry => {
    if (entry.isIntersecting) {
      entry.target.classList.add('visible');
      observer.unobserve(entry.target);
    }
  });
}, { threshold: 0.12 });
document.querySelectorAll('.reveal').forEach(el => observer.observe(el));

const tilt = document.querySelector('.tilt-card');
if (tilt && matchMedia('(pointer:fine)').matches && !matchMedia('(prefers-reduced-motion: reduce)').matches) {
  tilt.parentElement.addEventListener('mousemove', e => {
    const r = tilt.parentElement.getBoundingClientRect();
    const x = (e.clientX - r.left) / r.width - 0.5;
    const y = (e.clientY - r.top) / r.height - 0.5;
    tilt.style.transform = `rotateY(${x * 9 - 5}deg) rotateX(${-y * 7 + 2}deg) translateY(-3px)`;
  });
  tilt.parentElement.addEventListener('mouseleave', () => {
    tilt.style.transform = 'rotateY(-7deg) rotateX(3deg)';
  });
}

const galleryImage = document.querySelector('#gallery-image');
const galleryPanel = document.querySelector('#gallery-panel');
const tabs = [...document.querySelectorAll('.gallery-tab')];
let galleryTimer;
const selectTab = btn => {
  tabs.forEach(t => {
    const selected = t === btn;
    t.classList.toggle('active', selected);
    t.setAttribute('aria-selected', String(selected));
    t.tabIndex = selected ? 0 : -1;
  });
  galleryPanel.setAttribute('aria-labelledby', btn.id);
  galleryImage.style.opacity = '0';
  clearTimeout(galleryTimer);
  galleryTimer = setTimeout(() => {
    galleryImage.src = btn.dataset.image;
    galleryImage.alt = btn.dataset.alt;
    galleryImage.style.opacity = '1';
  }, 180);
};
tabs.forEach((btn, i) => {
  btn.addEventListener('click', () => selectTab(btn));
  btn.addEventListener('keydown', e => {
    const next = { ArrowRight: i + 1, ArrowLeft: i - 1, Home: 0, End: tabs.length - 1 }[e.key];
    if (next === undefined) return;
    e.preventDefault();
    const target = tabs[(next + tabs.length) % tabs.length];
    target.focus();
    selectTab(target);
  });
});

const form = document.querySelector('#contact-form');
const msg = document.querySelector('#form-message');
form?.addEventListener('submit', e => {
  e.preventDefault();
  const data = Object.fromEntries(new FormData(form));
  const texto = [
    'Olá, vim pelo site da IA-XTECH.',
    '',
    `*Nome:* ${data.nome || ''}`,
    `*Telefone:* ${data.telefone || ''}`,
    `*Empresa:* ${data.empresa || ''}`,
    `*Segmento:* ${data.segmento || ''}`,
    `*Mensagem:* ${data.mensagem || ''}`
  ].join('\n');
  const url = `https://wa.me/5534996790001?text=${encodeURIComponent(texto)}`;
  window.open(url, '_blank', 'noopener');
  msg.textContent = 'Abrimos o WhatsApp para concluir sua solicitação.';
});

document.querySelector('#year').textContent = new Date().getFullYear();
