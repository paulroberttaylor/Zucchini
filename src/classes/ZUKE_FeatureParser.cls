public class ZUKE_FeatureParser
{
	private static final String SCENARIO_KEYWORD = ZUKE_Scenario.SCENARIO_KEYWORD;
	private static final String OUTLINE_KEYWORD = ZUKE_ScenarioOutline.SCENARIO_OUTLINE_KEYWORD;

	public static List<ZUKE_FeatureSection> parseSections(String featureAsString)
	{
		List<ZUKE_FeatureSection> sections = new List<ZUKE_FeatureSection>();

		// Find all section boundaries (positions of "Scenario:" and "Scenario Outline:")
		List<SectionMarker> markers = findSectionMarkers(featureAsString);

		if (markers.isEmpty()) { return sections; }

		for (Integer i = 0; i < markers.size(); i++)
		{
			SectionMarker marker = markers[i];
			Integer bodyStart = marker.position + marker.keyword.length();
			Integer bodyEnd = (i + 1 < markers.size())
				? markers[i + 1].tagStartPosition
				: featureAsString.length();

			String body = featureAsString.substring(bodyStart, bodyEnd).trim();
			sections.add(new ZUKE_FeatureSection(body, marker.isOutline, marker.tags));
		}

		return sections;
	}

	@testVisible private static List<SectionMarker> findSectionMarkers(String featureAsString)
	{
		List<SectionMarker> markers = new List<SectionMarker>();

		// We need to find each Scenario: and Scenario Outline: in order
		// "Scenario Outline:" must be checked BEFORE "Scenario:" to avoid false matches
		String remaining = featureAsString;
		Integer offset = 0;

		while (String.isNotBlank(remaining))
		{
			Integer outlineIdx = remaining.indexOf(OUTLINE_KEYWORD);
			Integer scenarioIdx = remaining.indexOf(SCENARIO_KEYWORD);

			// No more sections found
			if (outlineIdx < 0 && scenarioIdx < 0) { break; }

			Boolean isOutline;
			Integer foundIdx;
			String foundKeyword;

			if (outlineIdx >= 0 && (scenarioIdx < 0 || outlineIdx <= scenarioIdx))
			{
				isOutline = true;
				foundIdx = outlineIdx;
				foundKeyword = OUTLINE_KEYWORD;
			}
			else
			{
				// Make sure this "Scenario:" is not part of "Scenario Outline:"
				if (scenarioIdx >= 0 && outlineIdx >= 0 && outlineIdx == scenarioIdx)
				{
					isOutline = true;
					foundIdx = outlineIdx;
					foundKeyword = OUTLINE_KEYWORD;
				}
				else
				{
					isOutline = false;
					foundIdx = scenarioIdx;
					foundKeyword = SCENARIO_KEYWORD;
				}
			}

			// Extract tags from lines immediately before this section marker
			Integer absolutePosition = offset + foundIdx;
			List<String> sectionTags = extractTagsBeforePosition(featureAsString, absolutePosition);
			Integer tagStartPosition = findTagStartPosition(featureAsString, absolutePosition);

			SectionMarker marker = new SectionMarker();
			marker.position = absolutePosition;
			marker.keyword = foundKeyword;
			marker.isOutline = isOutline;
			marker.tags = sectionTags;
			marker.tagStartPosition = tagStartPosition;
			markers.add(marker);

			// Move past this keyword
			Integer advanceBy = foundIdx + foundKeyword.length();
			remaining = remaining.substring(advanceBy);
			offset += advanceBy;
		}

		return markers;
	}

	@testVisible private static List<String> extractTagsBeforePosition(String text, Integer position)
	{
		if (position <= 0) { return new List<String>(); }
		String before = text.substring(0, position);
		// Get lines going backwards from position
		List<String> lines = before.split('\n');
		List<String> tagLines = new List<String>();

		// Walk backwards from the last line
		for (Integer i = lines.size() - 1; i >= 0; i--)
		{
			String line = lines[i].trim();
			if (line.startsWith('@'))
			{
				tagLines.add(line);
			}
			else
			{
				break;
			}
		}

		List<String> allTags = new List<String>();
		for (String tagLine : tagLines)
		{
			allTags.addAll(ZUKE_TagParser.parseTags(tagLine));
		}
		return allTags;
	}

	@testVisible private static Integer findTagStartPosition(String text, Integer keywordPosition)
	{
		if (keywordPosition <= 0) { return keywordPosition; }
		String before = text.substring(0, keywordPosition);
		List<String> lines = before.split('\n');

		// Walk backwards from the last line to find where tags start
		Integer tagStartLine = lines.size();
		for (Integer i = lines.size() - 1; i >= 0; i--)
		{
			String line = lines[i].trim();
			if (line.startsWith('@'))
			{
				tagStartLine = i;
			}
			else
			{
				break;
			}
		}

		if (tagStartLine == lines.size()) { return keywordPosition; }

		// Calculate the character position of tagStartLine
		Integer pos = 0;
		for (Integer i = 0; i < tagStartLine; i++)
		{
			pos += lines[i].length() + 1; // +1 for newline
		}
		return pos;
	}

	@testVisible private class SectionMarker
	{
		public Integer position;
		public String keyword;
		public Boolean isOutline;
		public List<String> tags;
		public Integer tagStartPosition;
	}
}
