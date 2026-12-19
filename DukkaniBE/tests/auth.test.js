import { describe, it } from 'node:test';
import assert from 'node:assert/strict';

const BASE_URL = 'http://localhost:3000/dukkaniApi/auth';

describe('POST /register - Validation & Edge Cases', () => {

  it('1. should return 400 when ownerName is empty', async () => {
    const res = await fetch(`${BASE_URL}/register/`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        storeName: 'Fawaha',
        ownerName: '', // input غلط (فاضي)
        gmail: `empty_owner_${Date.now()}@gmail.com`,
        ownerPassword: 'strongPassword123',
        ownerPhone: '01118716424'
      })
    });

    const data = await res.json();

    assert.equal(res.status, 400);
    assert.equal(data.success, false);
  });

  it('2. should return 400 when storeName has only spaces', async () => {
    const res = await fetch(`${BASE_URL}/register/`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        storeName: '   ', // مسافات بس بعد الـ trim تبقى فاضية
        ownerName: 'Toka',
        gmail: `spaces_${Date.now()}@gmail.com`,
        ownerPassword: 'strongPassword123',
        ownerPhone: '01118716425'
      })
    });

    const data = await res.json();

    assert.equal(res.status, 400);
    assert.equal(data.success, false);
  });

  it('3. should succeed (201) and then return 409 on duplicate email', async () => {
    const uniqueEmail = `test_${Date.now()}@gmail.com`;
    const payload = {
      storeName: 'Test Store',
      ownerName: 'Test Owner',
      gmail: uniqueEmail,
      ownerPassword: 'strongPassword123',
      ownerPhone: `011${Math.floor(10000000 + Math.random() * 90000000)}`
    };

    // أول مرة: المفروض تنجح 201
    const firstRes = await fetch(`${BASE_URL}/register/`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    });
    assert.equal(firstRes.status, 201);

    // تاني مرة بنفس الإيميل: المفروض تضرب 409 Conflict
    const secondRes = await fetch(`${BASE_URL}/register/`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    });
    const secondData = await secondRes.json();

    assert.equal(secondRes.status, 409);
    assert.equal(secondData.success, false);
  });

});