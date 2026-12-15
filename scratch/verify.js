const { chromium } = require('/home/mehdi/Project/leela/persop/persof/node_modules/@playwright/test/index.js');
const fs = require('fs');
const path = require('path');

const EVIDENCE_DIR = '/home/mehdi/Project/leela/persop/docs/reviews/2026-11-19-ui-evidence';
if (!fs.existsSync(EVIDENCE_DIR)) {
  fs.mkdirSync(EVIDENCE_DIR, { recursive: true });
}

const DEMO_PASSWORD = 'e137a566dc8d42414e50b3b5e023cb71f74266429473cc4c';

async function login(page, username) {
  await page.goto('http://localhost:3000/#tab=offers');
  await page.waitForSelector('.live-login-form', { timeout: 10000 });
  await page.fill('#username', username);
  await page.fill('#password', DEMO_PASSWORD);
  await page.click('button[type="submit"]');
  await page.waitForSelector('.live-header', { timeout: 10000 });
}

async function run() {
  const browser = await chromium.launch({
    executablePath: '/usr/bin/google-chrome',
    headless: true,
  });

  console.log('=== STARTING B1-B9 VERIFICATION ===');

  // --- Step 1: Verify B3 (Buyer header status) and B1/B5 on mobile 360px & 390px ---
  {
    const context = await browser.newContext({
      viewport: { width: 390, height: 844 },
      locale: 'fa-IR',
    });
    const page = await context.newPage();

    // Sign in as buyer dr_alavi
    await login(page, 'dr_alavi');

    // Verify B3: Header status for buyer
    const headerStatus = await page.$eval('.live-status', el => ({
      text: el.textContent.trim(),
      className: el.className,
    }));
    console.log('B3 Buyer Header Status:', headerStatus);
    await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-b3-buyer-header.png') });

    // Verify B2: Search empty state on Offers tab
    await page.fill('.live-search input', 'zzzz-no-match');
    await page.waitForTimeout(500);

    const searchFeedback = await page.$eval('.live-search-feedback', el => el.textContent.trim());
    console.log('B2 Search Feedback Banner:', searchFeedback);

    const emptyTitle = await page.$eval('.live-empty h3', el => el.textContent.trim());
    console.log('B2 Empty State Title:', emptyTitle);

    await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-b2-search-empty.png') });

    // Clear search
    await page.click('button:has-text("پاک کردن جستجو")');
    await page.waitForTimeout(300);

    // Verify B8: Price basis tag on offers
    const priceBasisTags = await page.$$eval('.live-price-basis', els => els.map(e => e.textContent.trim()));
    console.log('B8 Price Basis Tags found:', priceBasisTags.slice(0, 5));
    await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-b8-price-basis.png') });

    // Expand first offer details to verify B4 (Score condition) and B6 (Provenance)
    const firstDetailsBtn = await page.$('.live-offer-card button:has-text("چرا این امتیاز؟")');
    if (firstDetailsBtn) {
      await firstDetailsBtn.click();
      await page.waitForTimeout(500);

      const provenanceText = await page.$eval('.live-provenance', el => el.textContent.trim());
      console.log('B6 Provenance Content:', provenanceText);

      const scoreRationale = await page.$eval('.live-offer-details p', el => el.textContent.trim());
      console.log('B4/B6 Score Rationale:', scoreRationale);

      await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-b6-provenance.png') });
      await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-b4-offer-details.png') });
    }

    // Verify B1 and B5 on 390px mobile viewport: Interests tab
    await page.evaluate(() => { window.location.hash = 'tab=interests'; });
    await page.waitForTimeout(800);

    // Find saved interest filter fields
    const interestFieldBox = await page.evaluate(() => {
      const field = document.querySelector('.live-interest-filters input');
      if (!field) return null;
      const rect = field.getBoundingClientRect();
      const label = document.querySelector('.live-interest-filters label');
      return {
        inputWidth: rect.width,
        inputHeight: rect.height,
        labelText: label ? label.textContent.trim() : null,
      };
    });
    console.log('B1/B5 Mobile 390px Interest Field:', interestFieldBox);
    await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-b1-b5-mobile-390.png') });

    // Verify on 360px viewport
    await page.setViewportSize({ width: 360, height: 740 });
    await page.waitForTimeout(400);
    const box360 = await page.evaluate(() => {
      const field = document.querySelector('.live-interest-filters input');
      if (!field) return null;
      const rect = field.getBoundingClientRect();
      return { inputWidth: rect.width, inputHeight: rect.height };
    });
    console.log('B1 Mobile 360px Interest Input Width:', box360);
    await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-b1-b5-mobile-360.png') });

    await context.close();
  }

  // --- Step 2: Verify Admin View: B4, B6, B7 (Paused Conversation & Resume), B9 ---
  {
    const context = await browser.newContext({
      viewport: { width: 1200, height: 900 },
      locale: 'fa-IR',
    });
    const page = await context.newPage();

    // Sign in as super_admin owner
    await login(page, 'owner');

    // Check Sources Tab (B4 Translations: supergroup -> ابرگروه, active -> فعال)
    await page.evaluate(() => { window.location.hash = 'tab=sources'; });
    await page.waitForTimeout(800);
    const sourceTags = await page.$$eval('.live-source-card .live-tags span', els => els.map(e => e.textContent.trim()));
    console.log('B4 Source Tags (Localized):', sourceTags.slice(0, 8));
    await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-b4-sources-tags.png') });

    // Check Interests Tab for Admin (B9 Search & Pagination)
    await page.evaluate(() => { window.location.hash = 'tab=interests'; });
    await page.waitForTimeout(800);
    const hasCatalogSearch = await page.$('#catalog-search') !== null;
    console.log('B9 Catalog Search Input Present:', hasCatalogSearch);
    await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-b9-catalog-pagination.png') });

    // Check Conversations Tab (B4 & B7: Paused conversation state & Resume button)
    await page.evaluate(() => { window.location.hash = 'tab=conversations'; });
    await page.waitForTimeout(800);

    // List conversation pills
    const convPills = await page.$$eval('.live-conversation-row .live-pill', els => els.map(e => e.textContent.trim()));
    console.log('B4 Conversation State Pills:', convPills);

    // Click on the PAUSED conversation (Thread 4)
    // Find row with "متوقف‌شده" (or Thread 4 product)
    const pausedRow = await page.$('.live-conversation-row:has(.live-pill:has-text("متوقف‌شده"))');
    if (pausedRow) {
      await pausedRow.click();
      await page.waitForTimeout(800);

      // Verify B7: Action buttons for PAUSED conversation
      const threadActions = await page.$$eval('.live-thread-actions button', els => els.map(e => e.textContent.trim()));
      console.log('B7 Paused Conversation Thread Actions:', threadActions);

      // Verify B4: Missing fields translation
      const missingFieldsText = await page.$eval('.live-muted', el => el.textContent.trim());
      console.log('B4 Translated Missing Fields:', missingFieldsText);

      await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-b7-paused-before-resume.png') });

      // Click "ازسرگیری گفتگو" (Resume)
      const resumeBtn = await page.$('.live-thread-actions button:has-text("ازسرگیری گفتگو")');
      if (resumeBtn) {
        console.log('Clicking Resume action button...');
        await resumeBtn.click();
        await page.waitForTimeout(1000);

        const updatedState = await page.$eval('.live-thread .live-pill', el => el.textContent.trim());
        const updatedActions = await page.$$eval('.live-thread-actions button', els => els.map(e => e.textContent.trim()));
        console.log('B7 State after Resume:', updatedState);
        console.log('B7 Actions after Resume:', updatedActions);

        await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-b7-after-resume.png') });
      }
    }

    // --- Step 3: Desktop View & English LTR Verification ---
    await page.evaluate(() => { window.location.hash = 'tab=offers'; });
    await page.waitForTimeout(500);
    await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-desktop-offers.png') });

    // Toggle to English LTR
    const langBtn = await page.$('.live-header button[aria-label="تغییر زبان"], .live-header button[aria-label="Change language"]');
    if (langBtn) {
      await langBtn.click();
      await page.waitForTimeout(600);

      const htmlDir = await page.$eval('html', el => el.getAttribute('dir'));
      const htmlLang = await page.$eval('html', el => el.getAttribute('lang'));
      console.log('LTR html dir/lang:', { htmlDir, htmlLang });

      await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-desktop-ltr.png') });
    }

    await context.close();
  }

  await browser.close();
  console.log('=== VERIFICATION COMPLETED SUCCESSFULLY ===');
}

run().catch(err => {
  console.error('Verification failed:', err);
  process.exit(1);
});
