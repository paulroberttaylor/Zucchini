public class ZUKE_ScenarioOutline
{
	public static final String SCENARIO_OUTLINE_KEYWORD = 'Scenario Outline:';
	public static final String EXAMPLES_KEYWORD = 'Examples:';

	@testVisible private String outlineTemplate;
	@testVisible private String outlineName;
	@testVisible private List<Map<String, String>> examplesRows;

	public ZUKE_ScenarioOutline(String outlineAsString)
	{
		this.outlineTemplate = outlineAsString;
		parseOutline();
	}

	@testVisible private void parseOutline()
	{
		if (String.isBlank(outlineTemplate))
		{
			throw new ZUKE_MalformedScenarioException('Scenario Outline must not be blank.');
		}

		if (!outlineTemplate.contains(EXAMPLES_KEYWORD))
		{
			throw new ZUKE_MalformedScenarioException('Scenario Outline must contain an "Examples:" section. Outline = ' + outlineTemplate);
		}

		String beforeExamples = outlineTemplate.substringBefore(EXAMPLES_KEYWORD).trim();
		String examplesSection = outlineTemplate.substringAfter(EXAMPLES_KEYWORD).trim();

		outlineName = extractOutlineName(beforeExamples);
		examplesRows = parseExamplesTable(examplesSection);
	}

	@testVisible private String extractOutlineName(String beforeExamples)
	{
		String name = beforeExamples;
		if (name.contains('\n'))
		{
			name = name.substringBefore('\n');
		}
		return name.trim();
	}

	public List<String> expandToScenarioStrings()
	{
		List<String> expandedScenarios = new List<String>();

		String templateBody = outlineTemplate.substringBefore(EXAMPLES_KEYWORD).trim();
		// Remove the outline name line to get just the steps
		String stepsTemplate = templateBody;
		if (stepsTemplate.contains('\n'))
		{
			// Find where the steps start (first Given/When/Then keyword)
			String firstLine = stepsTemplate.substringBefore('\n').trim();
			if (!firstLine.startsWith('Given ') && !firstLine.startsWith('When ') && !firstLine.startsWith('Then '))
			{
				stepsTemplate = stepsTemplate.substringAfter('\n');
			}
		}

		Integer rowNumber = 0;
		for (Map<String, String> row : examplesRows)
		{
			rowNumber++;
			String scenarioBody = stepsTemplate;
			for (String placeholder : row.keySet())
			{
				scenarioBody = scenarioBody.replace('<' + placeholder + '>', row.get(placeholder));
			}

			// Check for unresolved placeholders
			if (scenarioBody.contains('<') && scenarioBody.contains('>'))
			{
				Pattern p = Pattern.compile('<([^>]+)>');
				Matcher m = p.matcher(scenarioBody);
				if (m.find())
				{
					throw new ZUKE_MalformedScenarioException(
						'Scenario Outline has unresolved placeholder <' + m.group(1) + '> in example row ' + rowNumber
						+ '. Ensure all placeholders are defined in the Examples table. Outline = ' + outlineName
					);
				}
			}

			String scenarioName = outlineName + ' -- Example ' + rowNumber;
			expandedScenarios.add(scenarioName + '\n' + scenarioBody);
		}

		return expandedScenarios;
	}

	public static List<Map<String, String>> parseExamplesTable(String examplesSection)
	{
		List<String> lines = new List<String>();
		for (String line : examplesSection.split('\n'))
		{
			String trimmed = line.trim();
			if (String.isNotBlank(trimmed) && trimmed.startsWith('|') && trimmed.endsWith('|'))
			{
				lines.add(trimmed);
			}
		}

		if (lines.size() < 2)
		{
			throw new ZUKE_MalformedScenarioException('Examples table must have a header row and at least one data row. Examples section = ' + examplesSection);
		}

		List<String> headers = parseTableRow(lines[0]);
		List<Map<String, String>> rows = new List<Map<String, String>>();

		for (Integer i = 1; i < lines.size(); i++)
		{
			List<String> values = parseTableRow(lines[i]);
			if (values.size() != headers.size())
			{
				throw new ZUKE_MalformedScenarioException(
					'Examples table row ' + i + ' has ' + values.size() + ' columns but header has ' + headers.size()
					+ ' columns. Row = ' + lines[i]
				);
			}

			Map<String, String> rowMap = new Map<String, String>();
			for (Integer j = 0; j < headers.size(); j++)
			{
				rowMap.put(headers[j], values[j]);
			}
			rows.add(rowMap);
		}

		return rows;
	}

	public static List<String> parseTableRow(String row)
	{
		List<String> cells = new List<String>();
		// Remove leading and trailing pipes, then split by pipe
		String inner = row.substring(1, row.length() - 1);
		for (String cell : inner.split('\\|'))
		{
			cells.add(cell.trim());
		}
		return cells;
	}

	public String getOutlineName() { return outlineName; }
	public List<Map<String, String>> getExamplesRows() { return examplesRows; }
}
