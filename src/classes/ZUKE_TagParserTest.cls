@isTest
private class ZUKE_TagParserTest
{
	@isTest
	static void testParseSingleTag()
	{
		List<String> tags = ZUKE_TagParser.parseTags('@smoke');
		System.assertEquals(1, tags.size());
		System.assertEquals('@smoke', tags[0]);
	}

	@isTest
	static void testParseMultipleTagsOnOneLine()
	{
		List<String> tags = ZUKE_TagParser.parseTags('@smoke @regression @critical');
		System.assertEquals(3, tags.size());
		System.assertEquals('@smoke', tags[0]);
		System.assertEquals('@regression', tags[1]);
		System.assertEquals('@critical', tags[2]);
	}

	@isTest
	static void testParseMultipleTagLines()
	{
		List<String> tags = ZUKE_TagParser.parseTags('@smoke\n@regression');
		System.assertEquals(2, tags.size());
		System.assertEquals('@smoke', tags[0]);
		System.assertEquals('@regression', tags[1]);
	}

	@isTest
	static void testParseBlankReturnsEmpty()
	{
		List<String> tags = ZUKE_TagParser.parseTags('');
		System.assertEquals(0, tags.size());
	}

	@isTest
	static void testParseNullReturnsEmpty()
	{
		List<String> tags = ZUKE_TagParser.parseTags(null);
		System.assertEquals(0, tags.size());
	}

	@isTest
	static void testNonTagLinesIgnored()
	{
		List<String> tags = ZUKE_TagParser.parseTags('This is not a tag\n@actual_tag\nAlso not a tag');
		System.assertEquals(1, tags.size());
		System.assertEquals('@actual_tag', tags[0]);
	}

	@isTest
	static void testStandaloneAtSignIgnored()
	{
		List<String> tags = ZUKE_TagParser.parseTags('@ @real_tag');
		System.assertEquals(1, tags.size());
		System.assertEquals('@real_tag', tags[0]);
	}
}
