@isTest
private class ZUKE_ScenarioOutlineTest
{
	@isTest
	static void testParseExamplesTable()
	{
		String examplesSection =
			'| start | eat | left |\n'
			+ '| 12    | 5   | 7    |\n'
			+ '| 20    | 5   | 15   |';

		List<Map<String, String>> rows = ZUKE_ScenarioOutline.parseExamplesTable(examplesSection);

		System.assertEquals(2, rows.size());
		System.assertEquals('12', rows[0].get('start'));
		System.assertEquals('5', rows[0].get('eat'));
		System.assertEquals('7', rows[0].get('left'));
		System.assertEquals('20', rows[1].get('start'));
		System.assertEquals('5', rows[1].get('eat'));
		System.assertEquals('15', rows[1].get('left'));
	}

	@isTest
	static void testParseTableRow()
	{
		List<String> cells = ZUKE_ScenarioOutline.parseTableRow('| hello | world | 42 |');
		System.assertEquals(3, cells.size());
		System.assertEquals('hello', cells[0]);
		System.assertEquals('world', cells[1]);
		System.assertEquals('42', cells[2]);
	}

	@isTest
	static void testExpandScenarioOutline()
	{
		String outlineText =
			'Eating zucchini\n'
			+ 'Given There are <start> zucchini\n'
			+ 'When I eat <eat> zucchini\n'
			+ 'Then I should have <left> zucchini\n'
			+ 'Examples:\n'
			+ '| start | eat | left |\n'
			+ '| 12    | 5   | 7    |\n'
			+ '| 20    | 5   | 15   |';

		ZUKE_ScenarioOutline outline = new ZUKE_ScenarioOutline(outlineText);
		List<String> expanded = outline.expandToScenarioStrings();

		System.assertEquals(2, expanded.size());
		System.assert(expanded[0].contains('There are 12 zucchini'));
		System.assert(expanded[0].contains('I eat 5 zucchini'));
		System.assert(expanded[0].contains('I should have 7 zucchini'));
		System.assert(expanded[0].contains('Example 1'));

		System.assert(expanded[1].contains('There are 20 zucchini'));
		System.assert(expanded[1].contains('I should have 15 zucchini'));
		System.assert(expanded[1].contains('Example 2'));
	}

	@isTest
	static void testMissingExamplesThrowsException()
	{
		String outlineText = 'Eating zucchini\nGiven There are <start> zucchini\nWhen I eat <eat> zucchini';

		try
		{
			ZUKE_ScenarioOutline outline = new ZUKE_ScenarioOutline(outlineText);
			System.assert(false, 'Should have thrown ZUKE_MalformedScenarioException');
		}
		catch (ZUKE_MalformedScenarioException e)
		{
			System.assert(e.getMessage().contains('Examples:'));
		}
	}

	@isTest
	static void testBlankOutlineThrowsException()
	{
		try
		{
			ZUKE_ScenarioOutline outline = new ZUKE_ScenarioOutline('');
			System.assert(false, 'Should have thrown ZUKE_MalformedScenarioException');
		}
		catch (ZUKE_MalformedScenarioException e)
		{
			System.assert(e.getMessage().contains('blank'));
		}
	}

	@isTest
	static void testExamplesTableMissingDataRows()
	{
		String examplesSection = '| start | eat | left |';

		try
		{
			ZUKE_ScenarioOutline.parseExamplesTable(examplesSection);
			System.assert(false, 'Should have thrown ZUKE_MalformedScenarioException');
		}
		catch (ZUKE_MalformedScenarioException e)
		{
			System.assert(e.getMessage().contains('header row'));
		}
	}

	@isTest
	static void testExamplesTableMismatchedColumns()
	{
		String examplesSection =
			'| start | eat | left |\n'
			+ '| 12    | 5   |';

		try
		{
			ZUKE_ScenarioOutline.parseExamplesTable(examplesSection);
			System.assert(false, 'Should have thrown ZUKE_MalformedScenarioException');
		}
		catch (ZUKE_MalformedScenarioException e)
		{
			System.assert(e.getMessage().contains('columns'));
		}
	}

	@isTest
	static void testOutlineName()
	{
		String outlineText =
			'My Outline Name\n'
			+ 'Given There are <n> items\n'
			+ 'When I process them\n'
			+ 'Examples:\n'
			+ '| n  |\n'
			+ '| 10 |';

		ZUKE_ScenarioOutline outline = new ZUKE_ScenarioOutline(outlineText);
		System.assertEquals('My Outline Name', outline.getOutlineName());
	}
}
