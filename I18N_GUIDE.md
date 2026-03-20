# i18next Implementation Guide - DurgaMaa Frontend

## Overview

The DurgaMaa React frontend now uses **i18next** for bilingual support (English + Hindi). All user-facing text should use translation keys instead of hardcoded strings.

---

## Setup Status, Test

✅ **Completed:**
- i18next dependencies installed
- i18n configuration file created (`src/i18n.js`)
- Translation files structure (`src/translations/en.json`, `src/translations/hi.json`)
- localStorage persistence configured (key: `durgamaa_lang`)
- Default language: English

⚠️ **In Progress:**
- Migrating components from custom `useTranslation` hook to i18next
- Expanding translation files with all UI strings

---

## How i18next is Configured

### Configuration File: `src/i18n.js`

```javascript
import i18n from 'i18next';
import { initReactI18next } from 'react-i18next';
import LanguageDetector from 'i18next-browser-languagedetector';
```

**Key Settings:**
- **Languages:** `en` (English), `hi` (Hindi)
- **Default:** `en`
- **Detection:** localStorage (`durgamaa_lang`) → navigator → default
- **Namespace:** `translation` (default)

---

## How to Use Translation Keys

### 1. Import useTranslation Hook

```javascript
import { useTranslation } from 'react-i18next';

const MyComponent = () => {
  const { t, i18n } = useTranslation();
  
  // Change language programmatically
  const changeLanguage = (lng) => {
    i18n.changeLanguage(lng);
  };
  
  return (
    <div>
      <h1>{t('common.welcome')}</h1>
      <button onClick={() => changeLanguage('hi')}>हिन्दी</button>
    </div>
  );
};
```

### 2. Using Translation Keys

**Simple keys:**
```javascript
t('header.home')  // Returns: "Home" or "होम"
```

**Nested keys:**
```javascript
t('donation.makeDonation')  // Returns: "Make a Donation" or "दान करें"
```

**With interpolation:**
```javascript
// Translation file:
"donationVerified": "✅ Your donation of ₹{{amount}} has been verified."

// Usage:
t('donation.donationVerified', { amount: 5000 })
// Returns: "✅ Your donation of ₹5,000 has been verified."
```

---

## Translation File Structure

### File: `src/translations/en.json`

```json
{
  "header": {
    "home": "Home",
    "about": "About"
  },
  "buttons": {
    "submit": "Submit",
    "cancel": "Cancel",
    "verify": "Verify",
    "reject": "Reject"
  },
  "admin": {
    "donationConfirmations": {
      "title": "Donation Confirmations",
      "pending": "Pending",
      "verified": "Verified",
      "rejected": "Rejected"
    }
  }
}
```

### File: `src/translations/hi.json`

```json
{
  "header": {
    "home": "होम",
    "about": "के बारे में"
  },
  "buttons": {
    "submit": "जमा करें",
    "cancel": "रद्द करें",
    "verify": "सत्यापित करें",
    "reject": "अस्वीकार करें"
  },
  "admin": {
    "donationConfirmations": {
      "title": "दान पुष्टि",
      "pending": "लंबित",
      "verified": "सत्यापित",
      "rejected": "अस्वीकृत"
    }
  }
}
```

---

## Common Translation Keys

### Buttons & Actions

```javascript
// Add to both en.json and hi.json:
"buttons": {
  "submit": "Submit",
  "cancel": "Cancel",
  "verify": "Verify",
  "reject": "Reject",
  "bookNow": "Book Now",
  "viewAll": "View All",
  "openMaps": "Open in Google Maps",
  "payViaUPI": "Pay via UPI App",
  "copy": "Copy",
  "viewScreenshot": "View Screenshot",
  "viewFullSize": "View Full Size",
  "delete": "Delete",
  "edit": "Edit",
  "save": "Save",
  "close": "Close",
  "logout": "Logout",
  "login": "Login",
  "back": "Back",
  "next": "Next",
  "previous": "Previous"
}
```

**Hindi translations:**
```json
"buttons": {
  "submit": "जमा करें",
  "cancel": "रद्द करें",
  "verify": "सत्यापित करें",
  "reject": "अस्वीकार करें",
  "bookNow": "अभी बुक करें",
  "viewAll": "सभी देखें",
  "openMaps": "गूगल मैप्स में खोलें",
  "payViaUPI": "UPI ऐप से भुगतान करें",
  "copy": "कॉपी करें",
  "viewScreenshot": "स्क्रीनशॉट देखें",
  "viewFullSize": "पूर्ण आकार देखें",
  "delete": "हटाएं",
  "edit": "संपादित करें",
  "save": "सहेजें",
  "close": "बंद करें",
  "logout": "लॉगआउट",
  "login": "लॉगिन",
  "back": "वापस",
  "next": "अगला",
  "previous": "पिछला"
}
```

### Common Messages

```json
"messages": {
  "loading": "Loading...",
  "submitting": "Submitting...",
  "success": "Success!",
  "error": "Error",
  "required": "This field is required",
  "invalid": "Invalid value",
  "noData": "No data available",
  "confirm": "Are you sure?",
  "saved": "Saved successfully",
  "deleted": "Deleted successfully",
  "updated": "Updated successfully"
}
```

### Admin Pages

```json
"admin": {
  "dashboard": "Dashboard",
  "donations": "Donations",
  "donationConfirmations": "Donation Confirmations",
  "updates": "Updates",
  "expenses": "Expenses",
  "events": "Events",
  "teamMembers": "Team Members",
  "pending": "Pending",
  "verified": "Verified",
  "rejected": "Rejected",
  "status": "Status",
  "actions": "Actions",
  "date": "Date",
  "name": "Name",
  "mobile": "Mobile",
  "amount": "Amount",
  "purpose": "Purpose",
  "method": "Method",
  "utr": "UTR/Transaction ID",
  "adminNote": "Admin Note",
  "noteRequired": "Admin note is required"
}
```

---

## Migration Steps for Components

### Step 1: Update Imports

**Before (old custom hook):**
```javascript
import { useTranslation } from '../hooks/useTranslation';
```

**After (i18next):**
```javascript
import { useTranslation } from 'react-i18next';
```

### Step 2: Replace Hardcoded Strings

**Before:**
```jsx
<button>Submit</button>
<h1>Donation Confirmations</h1>
<p>Verify donations by checking UTR/Transaction ID</p>
```

**After:**
```jsx
const { t } = useTranslation();

<button>{t('buttons.submit')}</button>
<h1>{t('admin.donationConfirmations.title')}</h1>
<p>{t('admin.donationConfirmations.description')}</p>
```

### Step 3: Add Missing Keys to Translation Files

1. Add English key to `src/translations/en.json`
2. Add Hindi translation to `src/translations/hi.json`
3. Use nested structure for organization

---

## Language Switcher Implementation

### In Header Component:

```javascript
import { useTranslation } from 'react-i18next';

const Header = () => {
  const { i18n } = useTranslation();
  
  const changeLanguage = (lng) => {
    i18n.changeLanguage(lng);
    // Language is automatically saved to localStorage as 'durgamaa_lang'
  };
  
  return (
    <button onClick={() => changeLanguage('en')}>English</button>
    <button onClick={() => changeLanguage('hi')}>हिन्दी</button>
  );
};
```

---

## Adding New Translation Keys

### Process:

1. **Identify the hardcoded text** in a component
2. **Create a descriptive key** following the pattern: `feature.section.key`
   - Example: `donation.form.submitButton`
   - Example: `admin.table.status`
3. **Add to both files:**
   - `src/translations/en.json` (English)
   - `src/translations/hi.json` (Hindi)
4. **Replace in component:**
   ```jsx
   // Before
   <button>Submit Donation</button>
   
   // After
   <button>{t('donation.form.submitButton')}</button>
   ```

### Key Naming Convention:

- Use camelCase: `submitButton`, `viewAllDonors`
- Organize by feature: `donation.*`, `admin.*`, `buttons.*`
- Keep keys descriptive: `makeDonation` not `md`

---

## Components to Migrate

### Priority 1 (High - Frequently Used):
- [ ] Header.jsx
- [ ] Footer.jsx
- [ ] TemplePaymentPanel.jsx
- [ ] AdminDonationConfirmations.jsx

### Priority 2 (Medium - Forms & Pages):
- [ ] MandirNirmaanSeva.jsx
- [ ] SevaBooking.jsx
- [ ] Donate.jsx
- [ ] Contact.jsx
- [ ] All Admin pages

### Priority 3 (Lower - Content Pages):
- [ ] Home.jsx
- [ ] About.jsx
- [ ] Services.jsx
- [ ] Special Events pages

---

## Testing Translations

### 1. Check for Missing Keys

In development mode, i18next will log warnings for missing translations:
```
i18next: missingKey en translation common.welcome common.welcome
```

### 2. Test Language Switching

1. Open the app
2. Click language switcher (EN ↔ HI)
3. Verify all text changes
4. Refresh page - language should persist

### 3. Verify localStorage

Open browser DevTools → Application → Local Storage → Check `durgamaa_lang` key

---

## Best Practices

### ✅ DO:
- Use nested keys for organization: `feature.section.key`
- Keep translations in both languages synchronized
- Use descriptive key names
- Test language switching after adding new keys

### ❌ DON'T:
- Don't hardcode text in JSX (except IDs/keys/technical values)
- Don't leave English text as fallback in Hindi translations
- Don't create flat key structures (use nesting)
- Don't forget to add both English and Hindi

---

## Troubleshooting

### Translation not updating?

1. Check if key exists in both `en.json` and `hi.json`
2. Verify key path matches: `t('feature.section.key')`
3. Check browser console for i18next warnings
4. Clear localStorage and refresh

### Language not persisting?

1. Check localStorage key: `durgamaa_lang`
2. Verify `i18next-browser-languagedetector` is configured
3. Check `src/i18n.js` detection settings

### Missing translations?

1. Add key to both `en.json` and `hi.json`
2. Use English as fallback temporarily
3. Test with `t('new.key', 'Fallback text')` syntax

---

## Quick Reference

### Get current language:
```javascript
const { i18n } = useTranslation();
console.log(i18n.language); // 'en' or 'hi'
```

### Change language:
```javascript
i18n.changeLanguage('hi');
```

### Check if language loaded:
```javascript
i18n.isInitialized; // true/false
```

### Force reload translations:
```javascript
i18n.reloadResources();
```

---

## Translation File Organization

Organize keys by feature/page:

```json
{
  "common": { ... },
  "header": { ... },
  "footer": { ... },
  "buttons": { ... },
  "messages": { ... },
  "home": { ... },
  "about": { ... },
  "services": { ... },
  "donation": { ... },
  "sevaBooking": { ... },
  "admin": {
    "dashboard": { ... },
    "donations": { ... },
    "donationConfirmations": { ... }
  }
}
```

---

## Next Steps

1. ✅ i18next is installed and configured
2. ⏳ Expand translation files with all missing keys
3. ⏳ Update Header component (example provided)
4. ⏳ Migrate remaining components systematically
5. ⏳ Test all pages with language switching
6. ⏳ Verify no hardcoded text remains

---

**Last Updated:** 2025-01-19  
**Status:** Setup Complete, Migration In Progress


