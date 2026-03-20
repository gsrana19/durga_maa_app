# 🌐 Language Switching Flow - Simplified View

## Quick Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    USER INTERACTION                         │
│                                                              │
│  User clicks: "Language / भाषा"                              │
│         │                                                    │
│         ▼                                                    │
│  Selects: "हिन्दी (HI)" or "English (EN)"                   │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│              Header Component                               │
│                                                              │
│  changeLanguage('hi')  ← Called                              │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│         LanguageProvider (Context)                          │
│                                                              │
│  1. setLanguage('hi')          ← Update state               │
│  2. localStorage.setItem(      ← Save to browser            │
│       'appLanguage', 'hi')                                   │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       │ Context value changes
                       │ (All components subscribed get notified)
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│      useTranslation() Hook (in each component)              │
│                                                              │
│  useEffect detects language change                          │
│         │                                                    │
│         ▼                                                   │
│  Load hi.json (instead of en.json)                          │
│         │                                                    │
│         ▼                                                   │
│  Update t() function with Hindi translations                │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│         All Components Re-render                           │
│                                                              │
│  Header:  "Home" → "होम"                                    │
│  Home:     All text → Hindi                                 │
│  About:    All text → Hindi                                 │
│  Services: All text → Hindi                                 │
│  Contact:  All text → Hindi                                 │
│  Donation: All text → Hindi                                │
│  Footer:   All text → Hindi                                 │
└─────────────────────────────────────────────────────────────┘
```

## Component Dependency Chain

```
App.js
  │
  ├─ LanguageProvider (Context Provider)
  │    │
  │    ├─ Provides: { language, changeLanguage }
  │    │
  │    └─ Wraps:
  │         │
  │         ├─ Header
  │         │   │
  │         │   ├─ useLanguage() → Gets language state
  │         │   ├─ useTranslation() → Gets t() function
  │         │   └─ Language Selector UI
  │         │
  │         ├─ Home
  │         │   │
  │         │   └─ useTranslation() → Gets t() function
  │         │       └─ Uses: t('home.title'), t('home.subtitle'), etc.
  │         │
  │         ├─ About
  │         │   └─ useTranslation() → Uses: t('about.*')
  │         │
  │         ├─ Services
  │         │   └─ useTranslation() → Uses: t('services.*')
  │         │
  │         ├─ Contact
  │         │   └─ useTranslation() → Uses: t('contact.*')
  │         │
  │         ├─ MandirNirmaanSeva
  │         │   └─ useTranslation() → Uses: t('donation.*')
  │         │
  │         └─ Footer
  │             └─ useTranslation() → Uses: t('footer.*')
```

## Translation File Lookup

```
Component calls: t('home.title')
                    │
                    ▼
         ┌──────────────────────┐
         │  useTranslation Hook  │
         └──────────┬─────────────┘
                    │
                    ├─ Get current language from context
                    │  (e.g., 'hi')
                    │
                    ▼
         ┌──────────────────────┐
         │  Load Translation File│
         │                      │
         │  if language === 'en'│
         │    → en.json          │
         │  else                 │
         │    → hi.json          │
         └──────────┬─────────────┘
                    │
                    ▼
         ┌──────────────────────┐
         │  Navigate JSON Path  │
         │                      │
         │  hi.json             │
         │    └─ home          │
         │       └─ title      │
         │                      │
         │  Result: "🕉️ दुर्गा मंदिर निर्माण सेवा 🕉️"
         └──────────────────────┘
```

## State Management Flow

```
┌─────────────────────────────────────────┐
│  LanguageProvider State                 │
│                                         │
│  const [language, setLanguage] =        │
│    useState('en')                       │
│                                         │
│  Initial: 'en' (or from localStorage)  │
└──────────────┬──────────────────────────┘
               │
               │ Provides via Context
               │
               ▼
┌─────────────────────────────────────────┐
│  All Components Subscribe                │
│                                         │
│  const { language } = useLanguage()     │
│                                         │
│  When language changes:                 │
│  → Components re-render                  │
│  → useTranslation() re-runs              │
│  → New translations loaded               │
└─────────────────────────────────────────┘
```

## localStorage Flow

```
┌─────────────────────────────────────────┐
│  Application Start                     │
│                                         │
│  LanguageProvider mounts                │
│    │                                    │
│    ├─ Check localStorage               │
│    │   Key: 'appLanguage'              │
│    │                                    │
│    │   ├─ Found: Use saved value      │
│    │   │  (e.g., 'hi')                │
│    │   │                                │
│    │   └─ Not Found: Default to 'en'   │
│    │                                    │
│    └─ Initialize state                 │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│  User Changes Language                  │
│                                         │
│  changeLanguage('hi') called           │
│    │                                    │
│    ├─ Update React state                │
│    │   setLanguage('hi')                │
│    │                                    │
│    └─ Save to localStorage             │
│       localStorage.setItem(             │
│         'appLanguage', 'hi')            │
│                                         │
│  Next time app loads:                  │
│  → Will use 'hi' automatically         │
└─────────────────────────────────────────┘
```

## Real-Time Example

### Before Language Change (English):
```
Header:  Home | About | Services | Contact
Home:    "A sacred place of devotion..."
Button:  "Book Your Seva"
```

### User Action:
```
Click: "Language / भाषा"
Select: "हिन्दी (HI)"
```

### After Language Change (Hindi):
```
Header:  होम | के बारे में | सेवाएं | संपर्क
Home:    "भक्ति, शांति और आध्यात्मिक ज्ञान का पवित्र स्थान"
Button:  "अपनी सेवा बुक करें"
```

**All changes happen instantly! No page reload needed.**

