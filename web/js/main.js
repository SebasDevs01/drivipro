/* ==========================================================================
   DriviPro - Lógica Interactiva, Animaciones y Simulador TripCalculator
   ========================================================================== */

document.addEventListener('DOMContentLoaded', () => {
    initHeaderAndNav();
    initScrollReveal();
    initHeroLiveOverlay();
    initTripSimulator();
    initFaqAccordion();
    initContactForm();
    initLanguageSwitcher();
});

/**
 * Formato de moneda colombiana/latinoamericana ($ 18.500)
 */
function formatCOP(value) {
    const rounded = Math.round(Number(value) || 0);
    return '$' + rounded.toLocaleString('es-CO');
}

/**
 * 1. Header sticky & Menú móvil
 */
function initHeaderAndNav() {
    const header = document.getElementById('header');
    const navToggle = document.getElementById('nav-toggle');
    const navMenu = document.getElementById('nav-menu');

    window.addEventListener('scroll', () => {
        if (!header) return;
        header.classList.toggle('scrolled', window.scrollY > 24);
    }, { passive: true });

    if (navToggle && navMenu) {
        navToggle.addEventListener('click', () => {
            const isOpen = navMenu.classList.toggle('open');
            navToggle.classList.toggle('active', isOpen);
            navToggle.setAttribute('aria-expanded', String(isOpen));
        });

        navMenu.querySelectorAll('.nav-link').forEach((link) => {
            link.addEventListener('click', () => {
                navMenu.classList.remove('open');
                navToggle.classList.remove('active');
                navToggle.setAttribute('aria-expanded', 'false');
            });
        });
    }
}

/**
 * 2. Animaciones de entrada al hacer scroll (IntersectionObserver)
 */
function initScrollReveal() {
    const elements = document.querySelectorAll('.reveal');
    if (!elements.length) return;

    if (!('IntersectionObserver' in window)) {
        elements.forEach((el) => el.classList.add('visible'));
        return;
    }

    const observer = new IntersectionObserver((entries, obs) => {
        entries.forEach((entry) => {
            if (entry.isIntersecting) {
                entry.target.classList.add('visible');
                obs.unobserve(entry.target);
            }
        });
    }, {
        threshold: 0.12,
        rootMargin: '0px 0px -40px 0px'
    });

    elements.forEach((el, idx) => {
        el.style.transitionDelay = `${Math.min((idx % 4) * 70, 210)}ms`;
        observer.observe(el);
    });
}

/**
 * 3. Tarjeta Overlay Animada del Hero (cicla entre Verde, Amarillo y Rojo)
 */
function initHeroLiveOverlay() {
    const card = document.getElementById('heroLiveOverlay');
    if (!card) return;

    const appEl = document.getElementById('heroOverlayApp');
    const badgeEl = document.getElementById('heroOverlayBadge');
    const fareEl = document.getElementById('heroOverlayFare');
    const metaEl = document.getElementById('heroOverlayMeta');
    const kmEl = document.getElementById('heroOverlayKm');
    const minEl = document.getElementById('heroOverlayMin');

    const scenarios = [
        {
            app: 'UBER DRIVER',
            state: 'ACCEPT',
            badge: 'ACEPTAR • EXCELENTE',
            fare: 18500,
            km: 6.2,
            min: 14
        },
        {
            app: 'DIDI CONDUCTOR',
            state: 'CAUTION',
            badge: 'PRECAUCIÓN • REGULAR',
            fare: 10200,
            km: 5.8,
            min: 18
        },
        {
            app: 'INDRIVE',
            state: 'REJECT',
            badge: 'RECHAZAR • BAJA TARIFA',
            fare: 6500,
            km: 6.0,
            min: 17
        }
    ];

    let index = 0;

    function renderScenario(item) {
        card.classList.remove('state-ACCEPT', 'state-CAUTION', 'state-REJECT');
        card.classList.add(`state-${item.state}`);

        badgeEl.classList.remove('verdict-ACCEPT', 'verdict-CAUTION', 'verdict-REJECT');
        badgeEl.classList.add(`verdict-${item.state}`);

        appEl.textContent = item.app;
        badgeEl.textContent = item.badge;
        fareEl.textContent = formatCOP(item.fare);
        metaEl.textContent = `${item.km.toFixed(1)} km • ${item.min} min`;
        kmEl.textContent = `${formatCOP(item.fare / item.km)} / km`;
        minEl.textContent = `${formatCOP(item.fare / item.min)} / min`;
    }

    renderScenario(scenarios[0]);

    setInterval(() => {
        index = (index + 1) % scenarios.length;
        card.style.transform = 'translateY(-4px) scale(0.99)';
        setTimeout(() => {
            renderScenario(scenarios[index]);
            card.style.transform = 'translateY(0) scale(1)';
        }, 160);
    }, 3600);
}

/**
 * 4. Simulador Interactivo TripCalculator (espejo de la lógica Kotlin/Dart)
 */
function initTripSimulator() {
    const ruleMinKm = document.getElementById('ruleMinKm');
    const ruleMinPerMin = document.getElementById('ruleMinPerMin');
    const ruleMinFare = document.getElementById('ruleMinFare');

    if (!ruleMinKm || !ruleMinPerMin || !ruleMinFare) return;

    const simFare = document.getElementById('simFare');
    const simPickupKm = document.getElementById('simPickupKm');
    const simTripKm = document.getElementById('simTripKm');
    const simMinutes = document.getElementById('simMinutes');

    const ruleKmVal = document.getElementById('ruleKmVal');
    const ruleMinVal = document.getElementById('ruleMinVal');
    const ruleFareVal = document.getElementById('ruleFareVal');

    const simOverlayBox = document.getElementById('simOverlayBox');
    const simVerdictBadge = document.getElementById('simVerdictBadge');
    const simFareDisplay = document.getElementById('simFareDisplay');
    const simRouteDisplay = document.getElementById('simRouteDisplay');
    const simPriceKm = document.getElementById('simPriceKm');
    const simPriceMin = document.getElementById('simPriceMin');
    const simScore = document.getElementById('simScore');
    const simExplanation = document.getElementById('simExplanation');

    const presets = {
        good: { fare: 18500, pickup: 1.2, trip: 5.0, minutes: 14 },
        caution: { fare: 10500, pickup: 1.5, trip: 4.5, minutes: 19 },
        bad: { fare: 6200, pickup: 2.1, trip: 4.4, minutes: 18 },
        long: { fare: 54000, pickup: 2.0, trip: 22.0, minutes: 38 }
    };

    function evaluateTrip() {
        const minKm = Number(ruleMinKm.value) || 2000;
        const minPerMin = Number(ruleMinPerMin.value) || 600;
        const minFare = Number(ruleMinFare.value) || 8000;

        ruleKmVal.textContent = `${formatCOP(minKm)} / km`;
        ruleMinVal.textContent = `${formatCOP(minPerMin)} / min`;
        ruleFareVal.textContent = formatCOP(minFare);

        const fare = Math.max(0, Number(simFare.value) || 0);
        const pickupKm = Math.max(0, Number(simPickupKm.value) || 0);
        const tripKm = Math.max(0.1, Number(simTripKm.value) || 0.1);
        const totalMinutes = Math.max(1, Number(simMinutes.value) || 1);

        const totalKm = pickupKm + tripKm;
        const pricePerKm = fare / totalKm;
        const pricePerMin = fare / totalMinutes;

        // Porcentaje promedio respecto a los 3 umbrales
        const ratioKm = pricePerKm / minKm;
        const ratioMin = pricePerMin / minPerMin;
        const ratioFare = fare / minFare;
        const minRatio = Math.min(ratioKm, ratioMin, ratioFare);
        const scorePct = Math.min(150, Math.round(minRatio * 100));

        let verdict = 'REJECT';
        let badgeText = 'ROJO • RECHAZAR';
        let explanation = 'Por debajo del 80% de tus umbrales mínimos. Conviene esperar una mejor oferta.';

        if (pricePerKm >= minKm && pricePerMin >= minPerMin && fare >= minFare) {
            verdict = 'ACCEPT';
            badgeText = 'VERDE • ACEPTAR';
            explanation = 'Cumple al 100% con tus reglas de $/km, $/min y tarifa mínima. Viaje altamente rentable.';
        } else if (
            pricePerKm >= minKm * 0.8 &&
            pricePerMin >= minPerMin * 0.8 &&
            fare >= minFare * 0.8
        ) {
            verdict = 'CAUTION';
            badgeText = 'AMARILLO • PRECAUCIÓN';
            explanation = 'Cumple entre el 80% y 99% de tus reglas mínimas. Evalúa si te acerca a una zona con alta demanda.';
        }

        simOverlayBox.classList.remove('state-ACCEPT', 'state-CAUTION', 'state-REJECT');
        simOverlayBox.classList.add(`state-${verdict}`);

        simVerdictBadge.classList.remove('verdict-ACCEPT', 'verdict-CAUTION', 'verdict-REJECT');
        simVerdictBadge.classList.add(`verdict-${verdict}`);
        simVerdictBadge.textContent = badgeText;

        simFareDisplay.textContent = formatCOP(fare);
        simRouteDisplay.textContent = `Distancia total: ${totalKm.toFixed(1)} km (${pickupKm.toFixed(1)} + ${tripKm.toFixed(1)}) • ${totalMinutes} min`;
        simPriceKm.textContent = formatCOP(pricePerKm);
        simPriceMin.textContent = formatCOP(pricePerMin);
        simScore.textContent = `${scorePct}%`;
        simExplanation.textContent = explanation;
    }

    [ruleMinKm, ruleMinPerMin, ruleMinFare, simFare, simPickupKm, simTripKm, simMinutes].forEach((input) => {
        input.addEventListener('input', evaluateTrip);
    });

    const presetButtons = document.querySelectorAll('.preset-btn');
    presetButtons.forEach((btn) => {
        btn.addEventListener('click', () => {
            presetButtons.forEach((b) => b.classList.remove('active'));
            btn.classList.add('active');
            const p = presets[btn.dataset.preset];
            if (!p) return;
            simFare.value = p.fare;
            simPickupKm.value = p.pickup;
            simTripKm.value = p.trip;
            simMinutes.value = p.minutes;
            evaluateTrip();
        });
    });

    evaluateTrip();
}

/**
 * 5. Acordeón FAQ
 */
function initFaqAccordion() {
    const items = document.querySelectorAll('.faq-item');
    items.forEach((item) => {
        const btn = item.querySelector('.faq-question');
        const answer = item.querySelector('.faq-answer');
        if (!btn || !answer) return;

        btn.addEventListener('click', () => {
            const isOpen = item.classList.contains('open');
            items.forEach((other) => {
                other.classList.remove('open');
                const otherAnswer = other.querySelector('.faq-answer');
                if (otherAnswer) otherAnswer.style.maxHeight = null;
            });

            if (!isOpen) {
                item.classList.add('open');
                answer.style.maxHeight = answer.scrollHeight + 'px';
            }
        });
    });
}

/**
 * 6. Formulario de Contacto (contacto.html)
 */
function initContactForm() {
    const form = document.getElementById('contact-form');
    const feedback = document.getElementById('form-feedback');
    if (!form) return;

    form.addEventListener('submit', (e) => {
        e.preventDefault();
        const submitBtn = form.querySelector('button[type="submit"]');
        const originalHtml = submitBtn.innerHTML;

        submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i><span>Enviando...</span>';
        submitBtn.disabled = true;

        setTimeout(() => {
            form.reset();
            submitBtn.innerHTML = originalHtml;
            submitBtn.disabled = false;
            if (feedback) {
                feedback.classList.add('visible');
                setTimeout(() => feedback.classList.remove('visible'), 6000);
            }
        }, 1200);
    });
}

/**
 * 7. Selector de Idioma rápido (ES / EN / PT)
 */
function initLanguageSwitcher() {
    const selector = document.getElementById('languageSelector');
    if (!selector) return;

    const dict = {
        es: {
            'nav.home': 'Inicio',
            'nav.simulator': 'Simulador',
            'nav.features': 'Características',
            'nav.apps': 'Apps',
            'nav.faq': 'FAQ',
            'nav.contact': 'Contacto',
            'nav.download': 'Descargar',
            'hero.badge': 'Copiloto Android en Tiempo Real • <100ms',
            'hero.ctaPrimary': 'Descargar para Android',
            'hero.ctaSecondary': 'Probar Simulador',
            'hero.stat1': 'Ganancias Mensuales',
            'hero.stat2': 'Cálculo del Overlay',
            'hero.stat3': 'Uber, DiDi, inDrive, Yango'
        },
        en: {
            'nav.home': 'Home',
            'nav.simulator': 'Simulator',
            'nav.features': 'Features',
            'nav.apps': 'Apps',
            'nav.faq': 'FAQ',
            'nav.contact': 'Contact',
            'nav.download': 'Download',
            'hero.badge': 'Real-Time Android Copilot • <100ms',
            'hero.ctaPrimary': 'Download for Android',
            'hero.ctaSecondary': 'Try Simulator',
            'hero.stat1': 'Monthly Earnings',
            'hero.stat2': 'Overlay Speed',
            'hero.stat3': 'Uber, DiDi, inDrive, Yango'
        },
        pt: {
            'nav.home': 'Início',
            'nav.simulator': 'Simulador',
            'nav.features': 'Recursos',
            'nav.apps': 'Apps',
            'nav.faq': 'FAQ',
            'nav.contact': 'Contato',
            'nav.download': 'Baixar',
            'hero.badge': 'Copiloto Android em Tempo Real • <100ms',
            'hero.ctaPrimary': 'Baixar para Android',
            'hero.ctaSecondary': 'Testar Simulador',
            'hero.stat1': 'Ganhos Mensais',
            'hero.stat2': 'Velocidade do Overlay',
            'hero.stat3': 'Uber, DiDi, inDrive, Yango'
        }
    };

    selector.addEventListener('change', (e) => {
        const lang = e.target.value;
        const strings = dict[lang] || dict.es;
        document.documentElement.lang = lang;
        document.querySelectorAll('[data-i18n]').forEach((el) => {
            const key = el.getAttribute('data-i18n');
            if (strings[key]) {
                el.textContent = strings[key];
            }
        });
    });
}
