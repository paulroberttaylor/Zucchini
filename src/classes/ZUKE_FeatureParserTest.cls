@isTest
private class ZUKE_FeatureParserTest
{
	@isTest
	static void testParseSingleScenario()
	{
		String featureText =
			'Feature: Test\n'
			+ '\tScenario: First\n'
			+ '\t\tGiven something\n'
			+ '\t\tWhen I do something\n'
			+ '\t\tThen it works';

		List<ZUKE_FeatureSection> sections = ZUKE_FeatureParser.parseSections(featureText);
		System.assertEquals(1, sections.size());
		System.assertEquals(false, sections[0].isScenarioOutline);
		System.assert(sections[0].body.contains('First'));
	}

	@isTest
	static void testParseMultipleScenarios()
	{
		String featureText =
			'Feature: Test\n'
			+ '\tScenario: First\n'
			+ '\t\tGiven something\n'
			+ '\t\tWhen I do A\n'
			+ '\t\tThen result A\n'
			+ '\tScenario: Second\n'
			+ '\t\tGiven something else\n'
			+ '\t\tWhen I do B\n'
			+ '\t\tThen result B';

		List<ZUKE_FeatureSection> sections = ZUKE_FeatureParser.parseSections(featureText);
		System.assertEquals(2, sections.size());
		System.assert(sections[0].body.contains('First'));
		System.assert(sections[1].body.contains('Second'));
	}

	@isTest
	static void testParseScenarioOutline()
	{
		String featureText =
			'Feature: Test\n'
			+ '\tScenario Outline: Parameterized\n'
			+ '\t\tGiven There are <n> items\n'
			+ '\t\tWhen I process them\n'
			+ '\t\tThen I should have <n> results\n'
			+ '\tExamples:\n'
			+ '\t| n  |\n'
			+ '\t| 10 |\n'
			+ '\t| 20 |';

		List<ZUKE_FeatureSection> sections = ZUKE_FeatureParser.parseSections(featureText);
		System.assertEquals(1, sections.size());
		System.assertEquals(true, sections[0].isScenarioOutline);
		System.assert(sections[0].body.contains('<n>'));
	}

	@isTest
	static void testParseMixedSections()
	{
		String featureText =
			'Feature: Test\n'
			+ '\tScenario: Normal\n'
			+ '\t\tGiven something\n'
			+ '\t\tWhen I do it\n'
			+ '\t\tThen done\n'
			+ '\tScenario Outline: Parameterized\n'
			+ '\t\tGiven There are <n> items\n'
			+ '\t\tWhen I process them\n'
			+ '\tExamples:\n'
			+ '\t| n  |\n'
			+ '\t| 10 |';

		List<ZUKE_FeatureSection> sections = ZUKE_FeatureParser.parseSections(featureText);
		System.assertEquals(2, sections.size());
		System.assertEquals(false, sections[0].isScenarioOutline);
		System.assertEquals(true, sections[1].isScenarioOutline);
	}

	@isTest
	static void testParseTaggedScenario()
	{
		String featureText =
			'Feature: Test\n'
			+ '\t@smoke @regression\n'
			+ '\tScenario: Tagged\n'
			+ '\t\tGiven something\n'
			+ '\t\tWhen I do it\n'
			+ '\t\tThen done';

		List<ZUKE_FeatureSection> sections = ZUKE_FeatureParser.parseSections(featureText);
		System.assertEquals(1, sections.size());
		System.assertEquals(2, sections[0].tags.size());
		System.assert(sections[0].tags.contains('@smoke'));
		System.assert(sections[0].tags.contains('@regression'));
	}

	@isTest
	static void testParseEmptyFeature()
	{
		List<ZUKE_FeatureSection> sections = ZUKE_FeatureParser.parseSections('Feature: Empty');
		System.assertEquals(0, sections.size());
	}
}
