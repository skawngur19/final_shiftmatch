const { expect, test } = require('@playwright/test');

async function enableAccessibility(page) {
  const accessibilityButton = page.getByRole('button', {
    name: 'Enable accessibility',
  });
  await accessibilityButton.focus();
  await accessibilityButton.press('Enter');
}

async function typeText(page, label, value) {
  await page.getByLabel(label, { exact: true }).pressSequentially(value);
}

async function openFreshApp(page) {
  await page.goto('/');
  await enableAccessibility(page);
  await expect(
    page.getByText('Local mode · data stays on this device'),
  ).toBeVisible();
}

async function signUpStudent(page, fullName, email, password) {
  await page.getByRole('button', { name: 'Create an Account' }).click();
  await page.getByText('Student Account', { exact: true }).click();
  await typeText(page, 'Full Name', fullName);
  await typeText(page, 'Program and School', 'BSCS · WVSU');
  await typeText(page, 'University Email', email);
  await typeText(page, 'Password', password);
  await page.getByRole('button', { name: 'Create Account & Continue' }).click();
  await expect(page.getByText(`Hello, ${fullName.split(' ')[0]}!`)).toBeVisible();
}

async function signUpBusiness(page, businessName, email, password) {
  await page.getByRole('button', { name: 'Create an Account' }).click();
  await page.getByText('Business Owner Account', { exact: true }).click();
  await typeText(page, 'Business Name', businessName);
  await typeText(page, 'Business Email', email);
  await typeText(page, 'Password', password);
  await page.getByRole('button', { name: 'Create Business Account & Continue' }).click();
  await expect(page.getByText('Business Dashboard')).toBeVisible();
}

async function signInStudent(page, email, password, firstName) {
  await page.getByRole('button', { name: 'Log In', exact: true }).click();
  await typeText(page, 'University Email', email);
  await typeText(page, 'Password', password);
  await page.getByRole('button', { name: 'Log In to ShiftMatch' }).click();
  await expect(page.getByText(`Hello, ${firstName}!`)).toBeVisible();
}

test('student sign-up survives reload and can sign in', async ({ page }) => {
  await openFreshApp(page);
  await signUpStudent(page, 'Avery Lee', 'avery@wvsu.edu.ph', 'avery-password');

  await page.reload();
  await enableAccessibility(page);
  await expect(page.getByRole('button', { name: 'Log In', exact: true })).toBeVisible();

  await signInStudent(page, 'avery@wvsu.edu.ph', 'avery-password', 'Avery');
});

test('business gigs and student applications are shared after reload', async ({
  page,
}) => {
  await openFreshApp(page);
  await signUpBusiness(
    page,
    'Harbor Cafe',
    'owner@harbor.com',
    'harbor-password',
  );

  await page.getByText('Gigs', { exact: true }).click();
  await page.getByRole('button', { name: 'Post Gig' }).first().click();
  await typeText(page, 'Role', 'Dishwasher');
  await typeText(page, 'Hourly rate (PHP)', '135');
  await typeText(page, 'Number of workers needed', '2');
  await typeText(page, 'Address', 'Iloilo City');
  await typeText(page, 'Job Description', 'Prepare and clean the kitchen.');
  await page.getByRole('button', { name: 'Post Gig' }).last().click();
  await expect(page.getByText('Dishwasher', { exact: true })).toBeVisible();

  await page.getByText('Business', { exact: true }).click();
  await page.getByRole('button', { name: 'Log Out' }).click();
  await signUpStudent(page, 'Avery Lee', 'avery@wvsu.edu.ph', 'avery-password');
  await page.getByText('Gigs', { exact: true }).click();
  await page.getByText('Dishwasher', { exact: true }).click();
  await page.getByRole('button', { name: 'Apply Now' }).click();
  await page.getByRole('button', { name: 'Submit Application' }).click();

  await page.reload();
  await enableAccessibility(page);
  await signInStudent(page, 'avery@wvsu.edu.ph', 'avery-password', 'Avery');
  await page.getByText('Profile', { exact: true }).click();
  await page.getByRole('button', { name: 'Settings' }).click();
  await page.getByRole('button', { name: 'Log Out' }).click();

  await page.getByRole('button', { name: 'Business Log In' }).click();
  await typeText(page, 'Business Email', 'owner@harbor.com');
  await typeText(page, 'Password', 'harbor-password');
  await page.getByRole('button', { name: 'Log In to Business Dashboard' }).click();
  await page.getByText('Applicants', { exact: true }).click();
  await expect(page.getByText('Avery Lee')).toBeVisible();
  await expect(page.getByText('avery@wvsu.edu.ph')).toBeVisible();
  await expect(page.getByText('Dishwasher', { exact: true })).toBeVisible();
});
