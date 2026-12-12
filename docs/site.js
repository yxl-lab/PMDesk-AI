'use strict';

const one = selector => document.querySelector(selector);
const all = selector => [...document.querySelectorAll(selector)];
const nav = one('#nav');
const toggle = one('.toggle');

function setMenu(open) {
  nav.classList.toggle('open', open);
  toggle.setAttribute('aria-expanded', String(open));
}
toggle.addEventListener('click', () => setMenu(!nav.classList.contains('open')));
document.addEventListener('click', e => {
  if (!toggle.contains(e.target)) setMenu(false);
});
document.addEventListener('keydown', e => {
  if (e.key === 'Escape' && nav.classList.contains('open')) {
    setMenu(false);
    toggle.focus();
  }
});
document.addEventListener('focusin', e => {
  if (!e.target.closest('header')) setMenu(false);
});

const steps = all('[data-step]');
const previews = all('[data-preview]');
function choose(index) {
  steps.forEach((button, i) => {
    const active = i === index;
    button.setAttribute('aria-expanded', String(active));
    document.getElementById(button.getAttribute('aria-controls')).hidden = !active;
    previews[i].hidden = !active;
  });
}

steps.forEach((button, i) => {
  button.addEventListener('click', () => {
    choose(i);
    if (matchMedia('(max-width: 800px)').matches && one('.previews').getBoundingClientRect().top < 0) {
      one('.previews').scrollIntoView({block: 'start'});
    }
  });
});
const heroImage = one('.hero-view img');
const themes = all('[data-theme]');
function setAppearance(theme) {
  const dark = theme === 'dark';
  heroImage.src = heroImage.dataset[theme];
  one('.window').classList.toggle('dark', dark);
  themes.forEach(button => button.setAttribute('aria-pressed', String(button.dataset.theme === theme)));
}
themes.forEach(button => button.addEventListener('click', () => setAppearance(button.dataset.theme)));
const language = one('.language');
const languagePath = language.getAttribute('href');
function syncLanguageLink() {
  const hash = ['#workflow', '#trace', '#features', '#faq', '#install'].includes(location.hash) ? location.hash : '';
  language.setAttribute('href', languagePath + hash);
}
syncLanguageLink();
window.addEventListener('hashchange', syncLanguageLink);

const gallery = one('.gallery');
const shots = all('[data-view]');
let current = 0;
function showShot(n) {
  current = (n + shots.length) % shots.length;
  const original = shots[current].querySelector('img');
  const full = one('.full');
  full.src = original.src;
  full.alt = original.alt;
  one('.count').textContent = (current + 1) + ' / ' + shots.length;
}
shots.forEach((button, i) => button.addEventListener('click', () => {
  showShot(i);
  gallery.showModal();
}));
one('.back').addEventListener('click', () => showShot(current - 1));
one('.forward').addEventListener('click', () => showShot(current + 1));
gallery.addEventListener('keydown', event => {
  if (event.key === 'ArrowRight') showShot(current + 1);
  if (event.key === 'ArrowLeft') showShot(current - 1);
});
const install = one('#install');
all('[data-install]').forEach(a => a.addEventListener('click', event => {
  event.preventDefault();
  install.showModal();
}));
if (location.hash === '#install') install.showModal();
all('dialog').forEach(dialog => {
  dialog.querySelector('.close').addEventListener('click', () => dialog.close());
  dialog.addEventListener('click', event => {
    if (event.target !== dialog) return;
    const rect = dialog.getBoundingClientRect();
    if (dialog === gallery || event.clientX < rect.left || event.clientX > rect.right ||
        event.clientY < rect.top || event.clientY > rect.bottom) dialog.close();
  });
});
install.addEventListener('close', () => {
  if (location.hash === '#install') history.replaceState(null, '', location.pathname + location.search);
  syncLanguageLink();
});
const copy = one('.copy');
copy.addEventListener('click', async () => {
  const code = one('.command code');
  try {
    await navigator.clipboard.writeText(code.textContent);
    copy.textContent = copy.dataset.done;
    setTimeout(() => { copy.textContent = copy.dataset.copy; }, 1800);
  } catch {
    const range = document.createRange();
    range.selectNodeContents(code);
    const selection = window.getSelection();
    selection.removeAllRanges();
    selection.addRange(range);
  }
});
