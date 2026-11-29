/* ==========================================================================
   DriviPro - Lógica Interactiva, Animaciones y Simulador TripCalculator
   ========================================================================== */

document.addEventListener('DOMContentLoaded', () => {
    initThemeToggle();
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
 * 7. Botón Modo Claro / Oscuro (con persistencia en localStorage)
 */
function initThemeToggle() {
    const toggleBtn = document.getElementById('themeToggle');
    const icon = document.getElementById('themeIcon');
    const savedTheme = localStorage.getItem('drivipro-theme') || 'dark';

    function applyTheme(theme) {
        if (theme === 'light') {
            document.documentElement.setAttribute('data-theme', 'light');
            if (icon) {
                icon.classList.remove('fa-sun');
                icon.classList.add('fa-moon');
            }
        } else {
            document.documentElement.removeAttribute('data-theme');
            if (icon) {
                icon.classList.remove('fa-moon');
                icon.classList.add('fa-sun');
            }
        }
        localStorage.setItem('drivipro-theme', theme);
    }

    applyTheme(savedTheme);

    if (toggleBtn) {
        toggleBtn.addEventListener('click', () => {
            const isLight = document.documentElement.getAttribute('data-theme') === 'light';
            applyTheme(isLight ? 'dark' : 'light');
        });
    }
}

/**
 * 8. Selector de Idioma (19 idiomas como Driveria + soporte RTL y persistencia)
 */
function initLanguageSwitcher() {
    const selector = document.getElementById('languageSelector');
    if (!selector) return;

    const rtlLangs = new Set(['ar', 'ur']);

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
            'hero.title': 'Decide cada viaje en <span class="text-gradient">menos de 2 segundos</span>',
            'hero.subtitle': 'DriviPro lee las ofertas de Uber, DiDi, inDrive y Yango en pantalla al instante, calcula tu ganancia por kilómetro y minuto, y te muestra un semáforo flotante para aceptar solo viajes rentables.',
            'hero.ctaPrimary': 'Descargar para Android',
            'hero.ctaSecondary': 'Probar Simulador',
            'hero.stat1': 'Ganancias Mensuales',
            'hero.stat2': 'Cálculo del Overlay',
            'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'Multiplataforma',
            'apps.title': 'Compatible con tus apps de conducción',
            'apps.subtitle': 'Detección automática mediante servicio de accesibilidad optimizado exclusivamente para las plataformas líderes de movilidad.',
            'features.kicker': 'Ingeniería para la Ruta',
            'features.title': '¿Por qué conducir con DriviPro?',
            'features.subtitle': 'Diseñado en modo oscuro de alto contraste para lectura nocturna y bajo el sol, sin quitar la vista del camino.'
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
            'hero.title': 'Decide every trip in <span class="text-gradient">under 2 seconds</span>',
            'hero.subtitle': 'DriviPro reads Uber, DiDi, inDrive, and Yango offers on screen in real time, calculates profit per km and minute, and shows a floating traffic-light overlay.',
            'hero.ctaPrimary': 'Download for Android',
            'hero.ctaSecondary': 'Try Simulator',
            'hero.stat1': 'Monthly Earnings',
            'hero.stat2': 'Overlay Speed',
            'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'Multi-Platform',
            'apps.title': 'Compatible with your driving apps',
            'apps.subtitle': 'Automatic detection via Android accessibility service optimized exclusively for leading mobility platforms.',
            'features.kicker': 'Built for the Road',
            'features.title': 'Why drive with DriviPro?',
            'features.subtitle': 'High-contrast design optimized for night driving and bright sunlight without taking your eyes off the road.'
        },
        zh: {
            'nav.home': '首页', 'nav.simulator': '模拟器', 'nav.features': '功能特点', 'nav.apps': '支持应用', 'nav.faq': '常见问题', 'nav.contact': '联系我们', 'nav.download': '下载',
            'hero.badge': '实时 Android 副驾 • <100ms',
            'hero.title': '不到 <span class="text-gradient">2 秒</span> 决定每一单',
            'hero.subtitle': 'DriviPro 实时读取屏幕上的网约车报价，计算每公里和每分钟收益，并通过悬浮红绿灯卡片助您只接高收益订单。',
            'hero.ctaPrimary': '下载 Android 版', 'hero.ctaSecondary': '试用模拟器',
            'hero.stat1': '月收入提升', 'hero.stat2': '悬浮窗速度', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': '多平台支持', 'apps.title': '兼容您的接单应用', 'apps.subtitle': '针对主流出行平台优化的无障碍实时识别。',
            'features.kicker': '专为道路打造', 'features.title': '为什么选择 DriviPro？', 'features.subtitle': '高对比度视觉设计，夜间与强光下均清晰易读。'
        },
        hi: {
            'nav.home': 'होम', 'nav.simulator': 'सिमुलेटर', 'nav.features': 'विशेषताएँ', 'nav.apps': 'ऐप्स', 'nav.faq': 'सवाल-जवाब', 'nav.contact': 'संपर्क', 'nav.download': 'डाउनलोड',
            'hero.badge': 'रियल-टाइम Android कोपायलट • <100ms',
            'hero.title': '<span class="text-gradient">2 सेकंड से कम</span> में हर राइड चुनें',
            'hero.subtitle': 'DriviPro स्क्रीन पर Uber, DiDi, inDrive और Yango के ऑफर तुरंत पढ़कर प्रति किमी और प्रति मिनट मुनाफा दिखाता है।',
            'hero.ctaPrimary': 'Android के लिए डाउनलोड करें', 'hero.ctaSecondary': 'सिमुलेटर आज़माएँ',
            'hero.stat1': 'मासिक कमाई', 'hero.stat2': 'ओवरले स्पीड', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'मल्टी-प्लेटफ़ॉर्म', 'apps.title': 'आपके ड्राइविंग ऐप्स के साथ संगत', 'apps.subtitle': 'प्रमुख राइडशेयर ऐप्स के लिए रीयल-टाइम पहचान।',
            'features.kicker': 'सड़क के लिए निर्मित', 'features.title': 'DriviPro क्यों चुनें?', 'features.subtitle': 'रात और तेज धूप में स्पष्ट दिखने वाला हाई-कॉन्ट्रास्ट डिज़ाइन।'
        },
        fr: {
            'nav.home': 'Accueil', 'nav.simulator': 'Simulateur', 'nav.features': 'Fonctionnalités', 'nav.apps': 'Applications', 'nav.faq': 'FAQ', 'nav.contact': 'Contact', 'nav.download': 'Télécharger',
            'hero.badge': 'Copilote Android en Temps Réel • <100ms',
            'hero.title': 'Décidez chaque course en <span class="text-gradient">moins de 2 secondes</span>',
            'hero.subtitle': 'DriviPro lit les offres Uber, DiDi, inDrive et Yango à l’écran en temps réel et affiche un feu tricolore flottant de rentabilité.',
            'hero.ctaPrimary': 'Télécharger sur Android', 'hero.ctaSecondary': 'Tester le Simulateur',
            'hero.stat1': 'Revenus Mensuels', 'hero.stat2': 'Vitesse Overlay', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'Multiplateforme', 'apps.title': 'Compatible avec vos apps VTC', 'apps.subtitle': 'Détection automatique optimisée pour les principales plateformes.',
            'features.kicker': 'Conçu pour la Route', 'features.title': 'Pourquoi conduire avec DriviPro ?', 'features.subtitle': 'Contraste élevé optimisé pour la conduite de nuit et en plein soleil.'
        },
        ar: {
            'nav.home': 'الرئيسية', 'nav.simulator': 'المحاكي', 'nav.features': 'المميزات', 'nav.apps': 'التطبيقات', 'nav.faq': 'الأسئلة', 'nav.contact': 'اتصل بنا', 'nav.download': 'تحميل',
            'hero.badge': 'مساعد أندرويد فوري • <100ms',
            'hero.title': 'قرر كل رحلة في <span class="text-gradient">أقل من ثانيتين</span>',
            'hero.subtitle': 'يقرأ DriviPro عروض Uber وDiDi وinDrive وYango على الشاشة لحظيًا ويحسب الربح لكل كيلومتر ودقيقة.',
            'hero.ctaPrimary': 'تحميل للأندرويد', 'hero.ctaSecondary': 'جرب المحاكي',
            'hero.stat1': 'الأرباح الشهرية', 'hero.stat2': 'سرعة البطاقة', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'متعدد المنصات', 'apps.title': 'متوافق مع تطبيقات القيادة', 'apps.subtitle': 'قراءة تلقائية فورية لأشهر تطبيقات النقل.',
            'features.kicker': 'مصمم للطريق', 'features.title': 'لماذا تقود مع DriviPro؟', 'features.subtitle': 'تصميم عالي التباين للقيادة الليلية وتحت أشعة الشمس.'
        },
        bn: {
            'nav.home': 'হোম', 'nav.simulator': 'সিমুলেটর', 'nav.features': 'বৈশিষ্ট্য', 'nav.apps': 'অ্যাপস', 'nav.faq': 'প্রশ্নোত্তর', 'nav.contact': 'যোগাযোগ', 'nav.download': 'ডাউনলোড',
            'hero.badge': 'রিয়েল-টাইম Android কোপাইলট • <100ms',
            'hero.title': '<span class="text-gradient">২ সেকেন্ডের কমে</span> প্রতিটি ট্রিপ বাছাই করুন',
            'hero.subtitle': 'DriviPro স্ক্রিন থেকে সাথে সাথে ট্রিপের ভাড়া ও দূরত্ব পড়ে প্রতি কিমি এবং মিনিটের লাভ দেখায়।',
            'hero.ctaPrimary': 'Android এর জন্য ডাউনলোড', 'hero.ctaSecondary': 'সিমুলেটর দেখুন',
            'hero.stat1': 'মাসিক আয়', 'hero.stat2': 'ওভারলে গতি', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'মাল্টি-প্ল্যাটফর্ম', 'apps.title': 'আপনার ড্রাইভিং অ্যাপের সাথে সামঞ্জস্যপূর্ণ', 'apps.subtitle': 'শীর্ষ রাইডশেয়ার অ্যাপের জন্য অপ্টিমাইজড।',
            'features.kicker': 'রাস্তার জন্য তৈরি', 'features.title': 'কেন DriviPro ব্যবহার করবেন?', 'features.subtitle': 'রাতের ড্রাইভিং ও রোদে পরিষ্কার দেখার জন্য হাই-কনট্রাস্ট ডিজাইন।'
        },
        pt: {
            'nav.home': 'Início', 'nav.simulator': 'Simulador', 'nav.features': 'Recursos', 'nav.apps': 'Apps', 'nav.faq': 'FAQ', 'nav.contact': 'Contato', 'nav.download': 'Baixar',
            'hero.badge': 'Copiloto Android em Tempo Real • <100ms',
            'hero.title': 'Decida cada corrida em <span class="text-gradient">menos de 2 segundos</span>',
            'hero.subtitle': 'O DriviPro lê ofertas da Uber, DiDi, inDrive e Yango na tela instantaneamente, calcula o ganho por km e minuto e exibe um semáforo flutuante.',
            'hero.ctaPrimary': 'Baixar para Android', 'hero.ctaSecondary': 'Testar Simulador',
            'hero.stat1': 'Ganhos Mensais', 'hero.stat2': 'Velocidade do Overlay', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'Multiplataforma', 'apps.title': 'Compatível com seus apps de corrida', 'apps.subtitle': 'Detecção automática otimizada para as principais plataformas de mobilidade.',
            'features.kicker': 'Feito para a Estrada', 'features.title': 'Por que dirigir com o DriviPro?', 'features.subtitle': 'Alto contraste otimizado para direção noturna e sob o sol.'
        },
        ur: {
            'nav.home': 'ہوم', 'nav.simulator': 'سمیولیٹر', 'nav.features': 'خصوصیات', 'nav.apps': 'ایپس', 'nav.faq': 'سوالات', 'nav.contact': 'رابطہ', 'nav.download': 'ڈاؤن لوڈ',
            'hero.badge': 'ریئل ٹائم اینڈرائیڈ کوپائلٹ • <100ms',
            'hero.title': '<span class="text-gradient">2 سیکنڈ سے کم</span> میں ہر رائیڈ کا فیصلہ کریں',
            'hero.subtitle': 'DriviPro اسکرین سے Uber، DiDi، inDrive اور Yango کی پیشکشیں پڑھ کر فوری منافع دکھاتا ہے۔',
            'hero.ctaPrimary': 'اینڈرائیڈ کے لیے ڈاؤن لوڈ', 'hero.ctaSecondary': 'سمیولیٹر آزمائیں',
            'hero.stat1': 'ماہانہ آمدنی', 'hero.stat2': 'اوورلے رفتار', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'ملٹی پلیٹ فارم', 'apps.title': 'آپ کی ڈرائیونگ ایپس کے ساتھ ہم آہنگ', 'apps.subtitle': 'اہم رائیڈ شیئر ایپس کے لیے فوری شناخت۔',
            'features.kicker': 'سڑک کے لیے تیار', 'features.title': 'DriviPro کیوں؟', 'features.subtitle': 'رات اور دھوپ میں واضح نظر آنے والا ہائی کنٹراسٹ ڈیزائن۔'
        },
        de: {
            'nav.home': 'Start', 'nav.simulator': 'Simulator', 'nav.features': 'Funktionen', 'nav.apps': 'Apps', 'nav.faq': 'FAQ', 'nav.contact': 'Kontakt', 'nav.download': 'Download',
            'hero.badge': 'Echtzeit-Android-Copilot • <100ms',
            'hero.title': 'Entscheide jede Fahrt in <span class="text-gradient">unter 2 Sekunden</span>',
            'hero.subtitle': 'DriviPro liest Uber-, DiDi-, inDrive- und Yango-Angebote live aus, berechnet Gewinn pro km und Minute und zeigt eine schwebende Ampel.',
            'hero.ctaPrimary': 'Für Android laden', 'hero.ctaSecondary': 'Simulator testen',
            'hero.stat1': 'Monatsgewinn', 'hero.stat2': 'Overlay-Tempo', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'Multi-Plattform', 'apps.title': 'Kompatibel mit deinen Fahrer-Apps', 'apps.subtitle': 'Automatische Erkennung für führende Mobilitätsplattformen.',
            'features.kicker': 'Für die Straße gebaut', 'features.title': 'Warum mit DriviPro fahren?', 'features.subtitle': 'Hoher Kontrast für Nachtfahrten und direktes Sonnenlicht.'
        },
        ru: {
            'nav.home': 'Главная', 'nav.simulator': 'Симулятор', 'nav.features': 'Функции', 'nav.apps': 'Приложения', 'nav.faq': 'FAQ', 'nav.contact': 'Контакты', 'nav.download': 'Скачать',
            'hero.badge': 'Android-копилот в реальном времени • <100мс',
            'hero.title': 'Оценивайте заказ <span class="text-gradient">менее чем за 2 секунды</span>',
            'hero.subtitle': 'DriviPro мгновенно считывает заказы Uber, DiDi, inDrive и Yango с экрана и показывает светофор доходности.',
            'hero.ctaPrimary': 'Скачать для Android', 'hero.ctaSecondary': 'Тест симулятора',
            'hero.stat1': 'Рост дохода', 'hero.stat2': 'Скорость оверлея', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'Мультиплатформа', 'apps.title': 'Совместимо с вашими агрегаторами', 'apps.subtitle': 'Мгновенное распознавание для ведущих сервисов такси.',
            'features.kicker': 'Для дороги', 'features.title': 'Почему выбирают DriviPro?', 'features.subtitle': 'Высокий контраст для ночной езды и яркого солнца.'
        },
        ja: {
            'nav.home': 'ホーム', 'nav.simulator': 'シミュレーター', 'nav.features': '機能', 'nav.apps': '対応アプリ', 'nav.faq': 'FAQ', 'nav.contact': 'お問い合わせ', 'nav.download': 'ダウンロード',
            'hero.badge': 'リアルタイム Android コパイロット • <100ms',
            'hero.title': '<span class="text-gradient">2秒以内</span>にすべての配車を判断',
            'hero.subtitle': 'DriviProは画面上のUber・DiDi・inDrive・Yangoのオファーを瞬時に解析し、km・分あたりの収益を信号機カードで表示します。',
            'hero.ctaPrimary': 'Android版をダウンロード', 'hero.ctaSecondary': 'シミュレーターを試す',
            'hero.stat1': '月間収益向上', 'hero.stat2': '表示速度', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'マルチプラットフォーム', 'apps.title': '主要配車アプリに対応', 'apps.subtitle': '主要モビリティアプリ向けに最適化された自動検出。',
            'features.kicker': '現場向け設計', 'features.title': 'DriviProが選ばれる理由', 'features.subtitle': '夜間運転や日差しの中でも見やすい高コントラスト設計。'
        },
        mr: {
            'nav.home': 'मुख्यपृष्ठ', 'nav.simulator': 'सिम्युलेटर', 'nav.features': 'वैशिष्ट्ये', 'nav.apps': 'अॅप्स', 'nav.faq': 'प्रश्नोत्तरे', 'nav.contact': 'संपर्क', 'nav.download': 'डाउनलोड',
            'hero.badge': 'रिअल-टाइम Android कोपायलट • <100ms',
            'hero.title': '<span class="text-gradient">२ सेकंदांपेक्षा कमी</span> वेळेत निर्णय घ्या',
            'hero.subtitle': 'DriviPro स्क्रीनवरील भाडे आणि अंतर त्वरित वाचून प्रति किमी व मिनिट नफा दाखवते.',
            'hero.ctaPrimary': 'Android साठी डाउनलोड', 'hero.ctaSecondary': 'सिम्युलेटर पहा',
            'hero.stat1': 'मासिक उत्पन्न', 'hero.stat2': 'ओव्हरले वेग', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'मल्टी-प्लॅटफॉर्म', 'apps.title': 'तुमच्या ड्रायव्हिंग अॅप्सशी सुसंगत', 'apps.subtitle': 'प्रमुख राइडशेअर अॅप्ससाठी त्वरित ओळख.',
            'features.kicker': 'रस्त्यासाठी बनवलेले', 'features.title': 'DriviPro का निवडावे?', 'features.subtitle': 'रात्री आणि उन्हात स्पष्ट दिसणारे हाय-कॉन्ट्रास्ट डिझाइन.'
        },
        te: {
            'nav.home': 'హోమ్', 'nav.simulator': 'సిమ్యులేటర్', 'nav.features': 'ఫీచర్లు', 'nav.apps': 'యాప్స్', 'nav.faq': 'ప్రశ్నలు', 'nav.contact': 'సంప్రదించండి', 'nav.download': 'డౌన్‌లోడ్',
            'hero.badge': 'రియల్-టైమ్ Android కోపైలట్ • <100ms',
            'hero.title': '<span class="text-gradient">2 సెకన్లలోపు</span> ప్రతి రైడ్ ఎంచుకోండి',
            'hero.subtitle': 'DriviPro స్క్రీన్‌పై Uber, DiDi, inDrive, Yango ఆఫర్లను చదివి కిమీ & నిమిషానికి లాభాన్ని చూపిస్తుంది.',
            'hero.ctaPrimary': 'Android కోసం డౌన్‌లోడ్', 'hero.ctaSecondary': 'సిమ్యులేటర్ ప్రయత్నించండి',
            'hero.stat1': 'నెలవారీ ఆదాయం', 'hero.stat2': 'ఓవర్‌లే వేగం', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'మల్టీ-ప్లాట్‌ఫాం', 'apps.title': 'మీ డ్రైవింగ్ యాప్స్‌తో అనుకూలం', 'apps.subtitle': 'ప్రధాన రైడ్ యాప్‌ల కోసం ఆప్టిమైజ్ చేయబడింది.',
            'features.kicker': 'రోడ్డు కోసం రూపొందించబడింది', 'features.title': 'DriviPro ఎందుకు?', 'features.subtitle': 'రాత్రి మరియు ఎండలో స్పష్టంగా కనిపించే హై-కాంట్రాస్ట్ డిజైన్.'
        },
        tr: {
            'nav.home': 'Ana Sayfa', 'nav.simulator': 'Simülatör', 'nav.features': 'Özellikler', 'nav.apps': 'Uygulamalar', 'nav.faq': 'SSS', 'nav.contact': 'İletişim', 'nav.download': 'İndir',
            'hero.badge': 'Gerçek Zamanlı Android Yardımcı • <100ms',
            'hero.title': 'Her yolculuğa <span class="text-gradient">2 saniyeden kısa</span> sürede karar verin',
            'hero.subtitle': 'DriviPro, Uber, DiDi, inDrive ve Yango tekliflerini anında okuyup km ve dakika başına kazancınızı trafik ışığı kartıyla gösterir.',
            'hero.ctaPrimary': 'Android için İndir', 'hero.ctaSecondary': 'Simülatörü Dene',
            'hero.stat1': 'Aylık Kazanç', 'hero.stat2': 'Arayüz Hızı', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'Çoklu Platform', 'apps.title': 'Sürüş uygulamalarınızla uyumlu', 'apps.subtitle': 'Önde gelen mobilite platformları için anlık algılama.',
            'features.kicker': 'Yol İçin Tasarlandı', 'features.title': 'Neden DriviPro?', 'features.subtitle': 'Gece sürüşü ve güneş ışığı için yüksek kontrastlı tasarım.'
        },
        vi: {
            'nav.home': 'Trang chủ', 'nav.simulator': 'Mô phỏng', 'nav.features': 'Tính năng', 'nav.apps': 'Ứng dụng', 'nav.faq': 'Hỏi đáp', 'nav.contact': 'Liên hệ', 'nav.download': 'Tải về',
            'hero.badge': 'Trợ lý Android Thời Gian Thực • <100ms',
            'hero.title': 'Quyết định mỗi chuyến trong <span class="text-gradient">dưới 2 giây</span>',
            'hero.subtitle': 'DriviPro đọc giá cước Uber, DiDi, inDrive, Yango trên màn hình và hiển thị thẻ đèn giao thông lợi nhuận tức thì.',
            'hero.ctaPrimary': 'Tải cho Android', 'hero.ctaSecondary': 'Thử Mô phỏng',
            'hero.stat1': 'Thu nhập hàng tháng', 'hero.stat2': 'Tốc độ Overlay', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'Đa nền tảng', 'apps.title': 'Tương thích các ứng dụng lái xe', 'apps.subtitle': 'Nhận diện tự động cho các nền tảng gọi xe hàng đầu.',
            'features.kicker': 'Thiết kế cho tài xế', 'features.title': 'Tại sao chọn DriviPro?', 'features.subtitle': 'Độ tương phản cao dễ đọc cả ban đêm và dưới nắng gắt.'
        },
        it: {
            'nav.home': 'Home', 'nav.simulator': 'Simulatore', 'nav.features': 'Funzioni', 'nav.apps': 'App', 'nav.faq': 'FAQ', 'nav.contact': 'Contatti', 'nav.download': 'Scarica',
            'hero.badge': 'Copilota Android in Tempo Reale • <100ms',
            'hero.title': 'Decidi ogni corsa in <span class="text-gradient">meno di 2 secondi</span>',
            'hero.subtitle': 'DriviPro legge le offerte Uber, DiDi, inDrive e Yango sullo schermo e mostra un semaforo flottante di redditività.',
            'hero.ctaPrimary': 'Scarica per Android', 'hero.ctaSecondary': 'Prova Simulatore',
            'hero.stat1': 'Guadagni Mensili', 'hero.stat2': 'Velocità Overlay', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'Multipiattaforma', 'apps.title': 'Compatibile con le tue app', 'apps.subtitle': 'Rilevamento automatico ottimizzato per le principali piattaforme.',
            'features.kicker': 'Creato per la Strada', 'features.title': 'Perché scegliere DriviPro?', 'features.subtitle': 'Design ad alto contrasto per guida notturna e sotto il sole.'
        },
        pl: {
            'nav.home': 'Start', 'nav.simulator': 'Symulator', 'nav.features': 'Funkcje', 'nav.apps': 'Aplikacje', 'nav.faq': 'FAQ', 'nav.contact': 'Kontakt', 'nav.download': 'Pobierz',
            'hero.badge': 'Asystent Android w Czasie Rzeczywistym • <100ms',
            'hero.title': 'Oceń każdy kurs w <span class="text-gradient">mniej niż 2 sekundy</span>',
            'hero.subtitle': 'DriviPro odczytuje oferty Uber, DiDi, inDrive i Yango z ekranu i wyświetla pływającą kartę opłacalności.',
            'hero.ctaPrimary': 'Pobierz na Androida', 'hero.ctaSecondary': 'Wypróbuj Symulator',
            'hero.stat1': 'Miesięczne Zarobki', 'hero.stat2': 'Szybkość Nakładki', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': 'Wieloplatformowość', 'apps.title': 'Zgodny z Twoimi aplikacjami', 'apps.subtitle': 'Automatyczne wykrywanie dla wiodących platform przewozowych.',
            'features.kicker': 'Stworzony na Drogę', 'features.title': 'Dlaczego DriviPro?', 'features.subtitle': 'Wysoki kontrast do jazdy nocą i w pełnym słońcu.'
        },
        ko: {
            'nav.home': '홈', 'nav.simulator': '시뮬레이터', 'nav.features': '기능', 'nav.apps': '호환 앱', 'nav.faq': 'FAQ', 'nav.contact': '문의', 'nav.download': '다운로드',
            'hero.badge': '실시간 Android 코파일럿 • <100ms',
            'hero.title': '<span class="text-gradient">2초 이내</span>에 모든 콜을 결정하세요',
            'hero.subtitle': 'DriviPro가 화면의 Uber, DiDi, inDrive, Yango 콜을 실시간으로 분석해 km·분당 수익을 신호등 카드로 보여줍니다.',
            'hero.ctaPrimary': 'Android 다운로드', 'hero.ctaSecondary': '시뮬레이터 체험',
            'hero.stat1': '월 수익 증가', 'hero.stat2': '오버레이 속도', 'hero.stat3': 'Uber, DiDi, inDrive, Yango',
            'apps.kicker': '멀티 플랫폼', 'apps.title': '주요 드라이버 앱 호환', 'apps.subtitle': '주요 모빌리티 플랫폼에 최적화된 자동 인식.',
            'features.kicker': '도로 위 최적화', 'features.title': '왜 DriviPro인가요?', 'features.subtitle': '야간 주행과 햇빛 아래서도 선명한 고대비 디자인.'
        }
    };

    function applyLanguage(lang) {
        const strings = dict[lang] || dict.es;
        document.documentElement.lang = lang;
        document.documentElement.dir = rtlLangs.has(lang) ? 'rtl' : 'ltr';
        localStorage.setItem('drivipro-lang', lang);

        document.querySelectorAll('[data-i18n]').forEach((el) => {
            const key = el.getAttribute('data-i18n');
            if (!strings[key]) return;
            if (key === 'hero.title') {
                el.innerHTML = strings[key];
            } else {
                el.textContent = strings[key];
            }
        });
    }

    const savedLang = localStorage.getItem('drivipro-lang') || 'es';
    if (dict[savedLang]) {
        selector.value = savedLang;
        applyLanguage(savedLang);
    }

    selector.addEventListener('change', (e) => {
        applyLanguage(e.target.value);
    });
}
