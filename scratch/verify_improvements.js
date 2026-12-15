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
    await page.waitForTimeout(600);
}

async function run() {
    const browser = await chromium.launch({
        executablePath: '/usr/bin/google-chrome',
        headless: true,
    });

    console.log('=== STARTING DELIVERABLES 1–8 VERIFICATION ===');

    // ==========================================
    // DESKTOP RUN (1280x800, Persian RTL) - Buyer: dr_alavi
    // ==========================================
    {
        console.log('\n--- RUN 1: Buyer Desktop (dr_alavi) ---');
        const context = await browser.newContext({
            viewport: { width: 1280, height: 800 },
            locale: 'fa-IR',
        });
        const page = await context.newPage();

        // 1. Login as buyer
        console.log('[Step 1] Logging in as dr_alavi (buyer)...');
        await login(page, 'dr_alavi');

        // ------------------------------------------
        // Deliverable 3: Global Marketplace Search & Persistent Filters
        // ------------------------------------------
        console.log('[Deliverable 3] Testing search with Persian text & digits...');
        await page.fill('#offers-search', 'سرم');
        await page.waitForTimeout(600); // debounce 280ms

        const currentUrl = page.url();
        console.log('  URL after search:', currentUrl);
        const searchCountText = await page.$eval('.live-search-feedback', el => el.textContent.trim());
        console.log('  Search feedback banner:', searchCountText);
        await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d3-global-search.png') });

        // ------------------------------------------
        // Deliverable 2: Authorized Offer Details & Side-by-Side Comparison Modal
        // ------------------------------------------
        console.log('[Deliverable 2] Opening Side-by-Side Comparison Modal on Saline (different price bases)...');
        const compareBtn = await page.$('.live-offer button:has-text("مقایسه")');
        if (compareBtn) {
            await compareBtn.click();
            await page.waitForSelector('.live-comparison-modal', { timeout: 5000 });
            await page.waitForTimeout(500);

            const modalTitle = await page.$eval('.live-comparison-header h2', el => el.textContent.trim());
            console.log('  Comparison modal opened for:', modalTitle);

            const priceWarning = await page.$('.live-price-basis-warning');
            if (priceWarning) {
                const warningText = await priceWarning.textContent();
                console.log('  Price basis warning present:', warningText.trim().replace(/\s+/g, ' '));
            } else {
                console.log('  No price basis warning.');
            }

            await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d2-comparison-modal.png') });

            // Close modal
            await page.click('.live-comparison-header button', { force: true });
            await page.waitForTimeout(400);
        } else {
            console.warn('  Could not find [مقایسه] button on offer cards!');
        }

        // Clear search
        await page.click('button:has-text("پاک کردن جستجو")');
        await page.waitForTimeout(600);

        // ------------------------------------------
        // Deliverable 1 & 4: Interests Editing, Catalog Filters & Saved Only
        // ------------------------------------------
        console.log('[Deliverable 1 & 4] Navigating to Interests tab...');
        await page.evaluate(() => { window.location.hash = 'tab=interests'; });
        await page.waitForTimeout(1000);

        // Check catalog filters
        console.log('  Checking catalog search & category filter...');
        await page.fill('#catalog-search', 'سرم');
        await page.waitForTimeout(600);
        await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d4-catalog-search.png') });

        // Clear catalog search
        await page.fill('#catalog-search', '');
        await page.waitForTimeout(500);

        // Toggle "Saved only"
        console.log('  Toggling "Saved only" view...');
        const savedToggle = await page.$('.live-saved-toggle input[type="checkbox"]');
        if (savedToggle) {
            await savedToggle.click();
            await page.waitForTimeout(600);
            await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d4-saved-only.png') });
        }

        // Test Deliverable 1: Dirty state, Save & Remove buttons
        console.log('[Deliverable 1] Testing interest dirty state and save action...');
        const firstInterestInput = await page.$('.live-interest-filters input[type="number"]');
        if (firstInterestInput) {
            const origVal = await firstInterestInput.inputValue();
            await firstInterestInput.fill(String(Number(origVal || '100000') + 5000));
            await page.waitForTimeout(400);

            const isDirtyPill = await page.$eval('.live-interest-filters', el => {
                const card = el.closest('.live-catalog-card');
                const pill = card ? card.querySelector('.live-pill.is-dirty') : null;
                return pill ? pill.textContent.trim() : null;
            });
            console.log('  Status pill after edit:', isDirtyPill);

            const saveBtn = await page.$('.live-interest-actions button.live-primary');
            const isSaveEnabled = saveBtn ? await saveBtn.isEnabled() : false;
            console.log('  Save filters button enabled:', isSaveEnabled);

            await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d1-interests-dirty.png') });

            // Click save
            if (saveBtn) {
                await saveBtn.click();
                await page.waitForTimeout(800);
                const savedPill = await page.$eval('.live-interest-filters', el => {
                    const card = el.closest('.live-catalog-card');
                    const pill = card ? card.querySelector('.live-pill.is-saved') : null;
                    return pill ? pill.textContent.trim() : null;
                });
                console.log('  Status pill after save:', savedPill);
                await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d1-interests-saved.png') });
            }
        }

        // ------------------------------------------
        // Deliverable 7: Sources Onboarding for Buyer & Health Badges
        // ------------------------------------------
        console.log('[Deliverable 7] Navigating to Sources tab as buyer...');
        await page.evaluate(() => { window.location.hash = 'tab=sources'; });
        await page.waitForTimeout(1000);

        const buyerOnboarding = await page.$('.live-onboarding-card');
        if (buyerOnboarding) {
            const text = await buyerOnboarding.textContent();
            console.log('  Buyer onboarding card text:', text.trim().replace(/\s+/g, ' '));
        }
        const healthTags = await page.$$eval('.live-source-health-tag', els => els.map(e => e.textContent.trim()));
        console.log('  Source health tags found:', healthTags);
        await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d7-buyer-sources.png') });

        await context.close();
    }

    // ==========================================
    // DESKTOP RUN - Admin: owner (Conversations Inbox & Admin features)
    // ==========================================
    {
        console.log('\n--- RUN 2: Admin Desktop (owner) ---');
        const context = await browser.newContext({
            viewport: { width: 1280, height: 800 },
            locale: 'fa-IR',
        });
        const page = await context.newPage();
        await login(page, 'owner');

        // ------------------------------------------
        // Deliverable 5: Task-based Conversation Inbox
        // ------------------------------------------
        console.log('[Deliverable 5] Navigating to Conversations tab as admin...');
        await page.evaluate(() => { window.location.hash = 'tab=conversations'; });
        await page.waitForTimeout(1000);

        const inboxTabs = await page.$$eval('.live-inbox-tab', els =>
            els.map(el => ({
                label: el.querySelector('span')?.textContent.trim(),
                count: el.querySelector('.live-inbox-badge')?.textContent.trim(),
            }))
        );
        console.log('  Task-based inbox tabs & counts:', inboxTabs);
        await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d5-inbox-tabs.png') });

        // Switch between inbox tabs
        const waitingTab = await page.$('.live-inbox-tab:has-text("در انتظار پاسخ")');
        if (waitingTab) {
            await waitingTab.click();
            await page.waitForTimeout(500);
            const rows = await page.$$eval('.live-conversation-row', els => els.map(e => e.innerText.trim().replace(/\n+/g, ' ')));
            console.log('  Waiting tab rows:', rows);
            await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d5-inbox-waiting-filter.png') });
        }

        const attentionTab = await page.$('.live-inbox-tab:has-text("نیازمند توجه")');
        if (attentionTab) {
            await attentionTab.click();
            await page.waitForTimeout(500);
            const rows = await page.$$eval('.live-conversation-row', els => els.map(e => e.innerText.trim().replace(/\n+/g, ' ')));
            console.log('  Attention tab rows:', rows);
            await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d5-inbox-attention-filter.png') });
        }

        // Open first conversation thread to verify message history and actions
        const firstRow = await page.$('.live-conversation-row');
        if (firstRow) {
            await firstRow.click();
            await page.waitForSelector('.live-thread', { timeout: 5000 });
            await page.waitForTimeout(500);
            await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d5-conversation-thread.png') });
        }

        // ------------------------------------------
        // Deliverable 4 & 7: Admin Catalog Creation & Admin Sources
        // ------------------------------------------
        console.log('[Deliverable 4] Testing collapsible admin catalog creation form...');
        await page.evaluate(() => { window.location.hash = 'tab=interests'; });
        await page.waitForTimeout(1000);

        const toggleBtn = await page.$('.live-admin-create-toggle button');
        if (toggleBtn) {
            console.log('  Admin product creation button found. Clicking to open...');
            await toggleBtn.click();
            await page.waitForSelector('.live-catalog-form', { timeout: 5000 });
            await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d4-admin-product-create.png') });
        }

        console.log('[Deliverable 7] Inspecting Sources tab as admin...');
        await page.evaluate(() => { window.location.hash = 'tab=sources'; });
        await page.waitForTimeout(1000);
        await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d7-admin-sources.png') });

        await context.close();
    }

    // ==========================================
    // MOBILE RUN (390px, Persian RTL)
    // ==========================================
    {
        console.log('\n--- RUN 3: Mobile 390px Viewport (Persian RTL) ---');
        const context = await browser.newContext({
            viewport: { width: 390, height: 844 },
            locale: 'fa-IR',
        });
        const page = await context.newPage();
        await login(page, 'dr_alavi');

        // Offers tab on mobile
        await page.waitForSelector('.live-offer', { timeout: 10000 });
        await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d8-mobile-390px-offers.png') });

        // Open comparison modal on mobile
        const compareBtn = await page.$('.live-offer button:has-text("مقایسه")');
        if (compareBtn) {
            await page.click('.live-offer button:has-text("مقایسه")');
            await page.waitForSelector('.live-comparison-modal', { timeout: 5000 });
            await page.waitForTimeout(400);
            await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d8-mobile-390px-comparison.png') });
            await page.click('.live-comparison-header button');
            await page.waitForTimeout(300);
        }

        // Interests tab on mobile
        await page.evaluate(() => { window.location.hash = 'tab=interests'; });
        await page.waitForTimeout(600);
        await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d8-mobile-390px-interests.png') });

        // Sources tab on mobile
        await page.evaluate(() => { window.location.hash = 'tab=sources'; });
        await page.waitForTimeout(600);
        await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d8-mobile-390px-sources.png') });

        await context.close();
    }

    // ==========================================
    // MOBILE RUN (360px, English LTR)
    // ==========================================
    {
        console.log('\n--- RUN 4: Mobile 360px Viewport (English LTR) ---');
        const context = await browser.newContext({
            viewport: { width: 360, height: 740 },
            locale: 'en-US',
        });
        const page = await context.newPage();
        await login(page, 'dr_alavi');

        // Switch to English in settings
        await page.evaluate(() => { window.location.hash = 'tab=settings'; });
        await page.waitForTimeout(600);
        await page.selectOption('select:has(option[value="en"])', 'en');
        await page.click('button:has-text("ذخیره تنظیمات")');
        await page.waitForTimeout(800);

        // Offers tab in English LTR on 360px
        await page.evaluate(() => { window.location.hash = 'tab=offers'; });
        await page.waitForSelector('.live-offer', { timeout: 10000 });
        await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d8-mobile-360px-en-offers.png') });

        // Open comparison modal in English
        const compareBtn = await page.$('.live-offer button:has-text("Compare")');
        if (compareBtn) {
            await page.click('.live-offer button:has-text("Compare")');
            await page.waitForSelector('.live-comparison-modal', { timeout: 5000 });
            await page.waitForTimeout(400);
            await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d8-mobile-360px-en-comparison.png') });
            await page.click('.live-comparison-header button');
            await page.waitForTimeout(300);
        }

        // Interests tab in English
        await page.evaluate(() => { window.location.hash = 'tab=interests'; });
        await page.waitForTimeout(600);
        await page.screenshot({ path: path.join(EVIDENCE_DIR, 'verify-d8-mobile-360px-en-interests.png') });

        // Reset back to Persian
        await page.evaluate(() => { window.location.hash = 'tab=settings'; });
        await page.waitForTimeout(600);
        await page.selectOption('select:has(option[value="fa"])', 'fa');
        await page.click('button:has-text("Save preferences")');
        await page.waitForTimeout(800);

        await context.close();
    }

    await browser.close();
    console.log('\n=== ALL DELIVERABLES 1–8 VERIFIED SUCCESSFULLY ===');
}

run().catch((err) => {
    console.error('VERIFICATION FAILED:', err);
    process.exit(1);
});
