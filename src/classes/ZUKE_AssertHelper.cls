@isTest
public class ZUKE_AssertHelper
{
	public static void assertInstanceOf (ZUKE_Step expectedStep, ZUKE_Step resultStep)
	{
			String expectedClassName = UTIL_ClassHelper.getName(expectedStep);
			String resultClassName 	 = UTIL_ClassHelper.getName(resultStep);
			System.assertEquals (expectedClassName, resultClassName);
	}

	/**
	 *  Assert two values are equal. Uses ZUKE_AssertException instead of
	 *  System.AssertException so it can be caught by the framework.
	 **/
	public static void assertEquals(Object expected, Object actual, String message)
	{
		if (expected != actual)
		{
			throw new ZUKE_AssertException(
				(String.isNotBlank(message) ? message + ' -- ' : '')
				+ 'Expected: ' + String.valueOf(expected)
				+ ', Actual: ' + String.valueOf(actual)
			);
		}
	}

	public static void assertEquals(Object expected, Object actual)
	{
		assertEquals(expected, actual, null);
	}

	/**
	 *  Assert a condition is true.
	 **/
	public static void assertTrue(Boolean condition, String message)
	{
		if (!condition)
		{
			throw new ZUKE_AssertException(
				String.isNotBlank(message) ? message : 'Expected true but was false'
			);
		}
	}

	public static void assertTrue(Boolean condition)
	{
		assertTrue(condition, null);
	}

	/**
	 *  Assert a condition is false.
	 **/
	public static void assertFalse(Boolean condition, String message)
	{
		if (condition)
		{
			throw new ZUKE_AssertException(
				String.isNotBlank(message) ? message : 'Expected false but was true'
			);
		}
	}

	public static void assertFalse(Boolean condition)
	{
		assertFalse(condition, null);
	}

	/**
	 *  Assert a value is not null.
	 **/
	public static void assertNotNull(Object value, String message)
	{
		if (value == null)
		{
			throw new ZUKE_AssertException(
				String.isNotBlank(message) ? message : 'Expected non-null value but was null'
			);
		}
	}

	public static void assertNotNull(Object value)
	{
		assertNotNull(value, null);
	}

	/**
	 *  Assert a value is null.
	 **/
	public static void assertNull(Object value, String message)
	{
		if (value != null)
		{
			throw new ZUKE_AssertException(
				String.isNotBlank(message) ? message : 'Expected null but was: ' + String.valueOf(value)
			);
		}
	}

	public static void assertNull(Object value)
	{
		assertNull(value, null);
	}

	/**
	 *  Assert a string contains a substring.
	 **/
	public static void assertContains(String expected, String actual, String message)
	{
		if (actual == null || !actual.contains(expected))
		{
			throw new ZUKE_AssertException(
				(String.isNotBlank(message) ? message + ' -- ' : '')
				+ 'Expected string to contain: "' + expected
				+ '", Actual: "' + actual + '"'
			);
		}
	}

	/**
	 *  Fail unconditionally with a message.
	 **/
	public static void fail(String message)
	{
		throw new ZUKE_AssertException(message);
	}
}
