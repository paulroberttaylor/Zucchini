public virtual class ZUKE_Scenario
{
	public static final String SCENARIO_KEYWORD = 'Scenario:';

	@testVisible private String	   name;
				 public  String getName() { return name; }

	@testVisible private ZUKE_Feature    feature;
				 public  ZUKE_Feature getFeature() { return feature; }

	@testVisible private String             scenarioAsString;
				 public  String getScenarioAsString() { return scenarioAsString; }

	@testVisible private List<ZUKE_Step> 	stepList				{ get; set; }

	@testVisible private Map<String, Object> scenarioValuesbyNameMap 	= new Map<String, Object>();
	public  Map<String, Object> getScenarioValuesbyNameMap() { return scenarioValuesbyNameMap; }

	@testVisible private List<String> tags = new List<String>();
	public  List<String> getTags() { return tags; }
	public  void setTags(List<String> tags) { this.tags = (tags != null) ? tags : new List<String>(); }

	// Data table and doc string storage for the current step being parsed
	@testVisible private Map<String, List<List<String>>> dataTablesByStep = new Map<String, List<List<String>>>();
	public List<List<String>> getDataTable(String stepText) { return dataTablesByStep.get(stepText); }

	@testVisible private Map<String, String> docStringsByStep = new Map<String, String>();
	public String getDocString(String stepText) { return docStringsByStep.get(stepText); }

	public ZUKE_Scenario(ZUKE_Feature feature, String scenarioAsString)
	{
		this.feature = feature;
		this.scenarioAsString = scenarioAsString;
		setName(scenarioAsString);

		// Extract data tables and doc strings from steps before parsing
		String processedScenario = extractDataTablesAndDocStrings(scenarioAsString);

		Map<ZUKE_StepTypeEnum, List<String>> stepAsStringListByStepTypeMap = ZUKE_StepListExtractionHelper.buildStepListByStepTypeMap(processedScenario);
		stepList = ZUKE_StepListConversionHelper.convertStringMapToStepList(feature.getName(), stepAsStringListByStepTypeMap);
	}

	@testVisible private ZUKE_Scenario(String scenarioAsString)
	{
		System.debug(LoggingLevel.WARN, '!!!!! Using test constructor without Feature parameter; limited functionality available');
		this.scenarioAsString = scenarioAsString;
	}

	@testVisible private void setName(String scenaroString)
	{
		String firstStepKeyWord = getFirstStepKeyWord();
		name = scenaroString.subStringBefore(firstStepKeyWord).trim();
		if (name.contains('\n')) { name = scenaroString.subStringBefore('\n').trim(); }
	}

	@testVisible private String getFirstStepKeyWord()
	{
		if 		(scenarioAsString.countMatches('Given ') > 0)  { return 'Given'; }
		else if (scenarioAsString.countMatches('When ')  > 0)  { return 'When';  }
		// We don't check for 'Then' because while a valid keyword, scenarios require "When" and (optionally) "Given" to be before.

		throw new ZUKE_IncompleteScenarioException ('Scenario requires at least one step indicated with the keyword "Given" or "When".  Scenario = ' + scenarioAsString);
	}

	@testVisible private String extractDataTablesAndDocStrings(String scenarioText)
	{
		List<String> lines = scenarioText.split('\n');
		List<String> processedLines = new List<String>();
		String currentStepText = null;
		Boolean inDocString = false;
		String docStringAccumulator = '';
		List<List<String>> currentTable = null;

		for (Integer i = 0; i < lines.size(); i++)
		{
			String line = lines[i];
			String trimmed = line.trim();

			// Check for doc string delimiters (""" or ```)
			if (trimmed == '\"\"\"' || trimmed == '```')
			{
				if (inDocString)
				{
					// End doc string
					if (currentStepText != null)
					{
						docStringsByStep.put(currentStepText, docStringAccumulator);
					}
					inDocString = false;
					docStringAccumulator = '';
				}
				else
				{
					// Start doc string
					inDocString = true;
					// Flush any pending table
					if (currentTable != null && currentStepText != null)
					{
						dataTablesByStep.put(currentStepText, currentTable);
						currentTable = null;
					}
				}
				continue;
			}

			if (inDocString)
			{
				if (String.isNotBlank(docStringAccumulator))
				{
					docStringAccumulator += '\n';
				}
				docStringAccumulator += line;
				continue;
			}

			// Check for table rows
			if (trimmed.startsWith('|') && trimmed.endsWith('|'))
			{
				if (currentTable == null)
				{
					currentTable = new List<List<String>>();
				}
				currentTable.add(ZUKE_ScenarioOutline.parseTableRow(trimmed));
				continue;
			}
			else
			{
				// Flush any pending table
				if (currentTable != null && currentStepText != null)
				{
					dataTablesByStep.put(currentStepText, currentTable);
					currentTable = null;
				}
			}

			// Check if this line is a step keyword line
			if (trimmed.startsWith('Given ') || trimmed.startsWith('When ') || trimmed.startsWith('Then ')
				|| trimmed.startsWith('And ') || trimmed.startsWith('But '))
			{
				// Extract the step text (without the keyword for And/But tracking purposes)
				currentStepText = trimmed;
				if (trimmed.startsWith('Given ')) { currentStepText = trimmed.substring(6).trim(); }
				else if (trimmed.startsWith('When ')) { currentStepText = trimmed.substring(5).trim(); }
				else if (trimmed.startsWith('Then ')) { currentStepText = trimmed.substring(5).trim(); }
				else if (trimmed.startsWith('And ')) { currentStepText = trimmed.substring(4).trim(); }
				else if (trimmed.startsWith('But ')) { currentStepText = trimmed.substring(4).trim(); }
			}

			processedLines.add(line);
		}

		// Flush any remaining table
		if (currentTable != null && currentStepText != null)
		{
			dataTablesByStep.put(currentStepText, currentTable);
		}

		return String.join(processedLines, '\n');
	}

	public virtual boolean test()
	{
		// Run before-scenario hooks
		ZUKE_HookRegistry.runBeforeScenario(this);

		for (ZUKE_Step step : stepList)
		{
			Boolean   testFails       = false;
			Exception caughtException = null;
			try  {  if ((step != null) && (!step.test(this))) { testFails = true; } }

			// IMPORTANT NOTE:  Can NOT catch System.AssertException
			catch (Exception ex)
			{
				testFails       = true;
				caughtException = ex;
			}

			if (testFails)
			{
				// Run after-scenario hooks even on failure
				ZUKE_HookRegistry.runAfterScenario(this);
				throw new ZUKE_ScenarioTestFailureException(this, step, caughtException);
			}

		}

		// Run after-scenario hooks
		ZUKE_HookRegistry.runAfterScenario(this);

		return true;
	}

}
