@isTest
private class ZUKE_AssertHelperTest
{
	@isTest
	static void testAssertEqualsPass()
	{
		// Should not throw
		ZUKE_AssertHelper.assertEquals(42, 42, 'Values should match');
		ZUKE_AssertHelper.assertEquals('hello', 'hello');
	}

	@isTest
	static void testAssertEqualsFail()
	{
		try
		{
			ZUKE_AssertHelper.assertEquals(42, 99, 'Number mismatch');
			System.assert(false, 'Should have thrown');
		}
		catch (ZUKE_AssertException e)
		{
			System.assert(e.getMessage().contains('Number mismatch'));
			System.assert(e.getMessage().contains('42'));
			System.assert(e.getMessage().contains('99'));
		}
	}

	@isTest
	static void testAssertTruePass()
	{
		ZUKE_AssertHelper.assertTrue(true, 'Should be true');
		ZUKE_AssertHelper.assertTrue(true);
	}

	@isTest
	static void testAssertTrueFail()
	{
		try
		{
			ZUKE_AssertHelper.assertTrue(false, 'Custom message');
			System.assert(false, 'Should have thrown');
		}
		catch (ZUKE_AssertException e)
		{
			System.assert(e.getMessage().contains('Custom message'));
		}
	}

	@isTest
	static void testAssertFalsePass()
	{
		ZUKE_AssertHelper.assertFalse(false, 'Should be false');
		ZUKE_AssertHelper.assertFalse(false);
	}

	@isTest
	static void testAssertFalseFail()
	{
		try
		{
			ZUKE_AssertHelper.assertFalse(true);
			System.assert(false, 'Should have thrown');
		}
		catch (ZUKE_AssertException e)
		{
			System.assert(e.getMessage().contains('Expected false'));
		}
	}

	@isTest
	static void testAssertNotNullPass()
	{
		ZUKE_AssertHelper.assertNotNull('value', 'Should not be null');
		ZUKE_AssertHelper.assertNotNull('value');
	}

	@isTest
	static void testAssertNotNullFail()
	{
		try
		{
			ZUKE_AssertHelper.assertNotNull(null, 'Was null');
			System.assert(false, 'Should have thrown');
		}
		catch (ZUKE_AssertException e)
		{
			System.assert(e.getMessage().contains('Was null'));
		}
	}

	@isTest
	static void testAssertNullPass()
	{
		ZUKE_AssertHelper.assertNull(null, 'Should be null');
		ZUKE_AssertHelper.assertNull(null);
	}

	@isTest
	static void testAssertNullFail()
	{
		try
		{
			ZUKE_AssertHelper.assertNull('not null');
			System.assert(false, 'Should have thrown');
		}
		catch (ZUKE_AssertException e)
		{
			System.assert(e.getMessage().contains('Expected null'));
		}
	}

	@isTest
	static void testAssertContainsPass()
	{
		ZUKE_AssertHelper.assertContains('world', 'hello world', 'Should contain');
	}

	@isTest
	static void testAssertContainsFail()
	{
		try
		{
			ZUKE_AssertHelper.assertContains('missing', 'hello world', 'Not found');
			System.assert(false, 'Should have thrown');
		}
		catch (ZUKE_AssertException e)
		{
			System.assert(e.getMessage().contains('Not found'));
		}
	}

	@isTest
	static void testFail()
	{
		try
		{
			ZUKE_AssertHelper.fail('Intentional failure');
			System.assert(false, 'Should have thrown');
		}
		catch (ZUKE_AssertException e)
		{
			System.assertEquals('Intentional failure', e.getMessage());
		}
	}
}
