public virtual class ZUKE_Feature
{
	@testVisible private static ZUKE_StaticResourceDao staticResourceDao = new ZUKE_StaticResourceDao();

	@testVisible private String    name;
	public  String getName() { return name; }

	@testVisible private String 			 featureAsString;
	@testVisible private List<ZUKE_Scenario> scenarioList;

	@testVisible private List<String> tags = new List<String>();
	public List<String> getTags() { return tags; }

	@testVisible private String backgroundAsString;

	public ZUKE_Feature(String name, List<ZUKE_Scenario> scenarioList)
	{
		this.name         = name;
		this.scenarioList = scenarioList;
	}

	public ZUKE_Feature(String staticResourceName)
	{
		name = staticResourceName;
		StaticResource resource = staticResourceDao.get(name);
		convert(resource.body);
	}

	// ---------------------------------------------------------------------------------------

	public boolean test()
	{
		return test(null);
	}

	public boolean test(Set<String> tagFilter)
	{
		List<ZUKE_FeatureTestFailureException> testFailureExceptionList = new List<ZUKE_FeatureTestFailureException>();

		// Run before-feature hooks
		ZUKE_HookRegistry.runBeforeFeature(this);

		for (Zuke_Scenario scenario : scenarioList)
		{
			// Tag filtering: skip scenarios that don't match the filter
			if (tagFilter != null && !tagFilter.isEmpty())
			{
				if (!scenarioMatchesTags(scenario, tagFilter)) { continue; }
			}

			Boolean   testFails       = false;
			Exception caughtException = null;

			try { if (!scenario.test()) { testFails = true;  /** This should never happen! **/ } }

			// IMPORTANT NOTE:  Can NOT catch System.AssertException
			catch (Exception ex)
			{
				testFails       = true;
				caughtException = ex;
			}

			if (testFails)
			{
				testFailureExceptionList.add(new ZUKE_FeatureTestFailureException(this, scenario, caughtException));
			}
		}

		// Run after-feature hooks
		ZUKE_HookRegistry.runAfterFeature(this);

		List<ZUKE_UnmatchableStepException> unmatchedStepExceptionList = ZUKE_StepListConversionHelper.getUnmatchedStepExceptionList(name);
		if ((unmatchedStepExceptionList != null) && (!unmatchedStepExceptionList.isEmpty()))
		{
			throw new ZUKE_UnmatchableStepsException(this, unmatchedStepExceptionList);
		}

		if (!testFailureExceptionList.isEmpty())
		{
			throw new ZUKE_FeatureTestFailuresException(this, testFailureExceptionList);
		}

		return true;
	}

	public static Boolean test(String staticResourceName)
	{
		return (new ZUKE_Feature(staticResourceName)).test();
	}

	public static Boolean test(String staticResourceName, Set<String> tagFilter)
	{
		return (new ZUKE_Feature(staticResourceName)).test(tagFilter);
	}

	@testVisible private Boolean scenarioMatchesTags(ZUKE_Scenario scenario, Set<String> tagFilter)
	{
		// Feature-level tags apply to all scenarios
		for (String tag : tags)
		{
			if (tagFilter.contains(tag)) { return true; }
		}
		// Scenario-level tags
		for (String tag : scenario.getTags())
		{
			if (tagFilter.contains(tag)) { return true; }
		}
		return false;
	}

	// ---------------------------------------------------------------------------------------


	@testVisible private void convert (blob featureResourceBodyBlob)
	{
		featureAsString = featureResourceBodyBlob.toString();
		extractTags();
		extractBackground();
		buildScenarioList();
	}

	@testVisible private void extractTags()
	{
		// Tags appear before "Feature:" keyword as lines starting with @
		String beforeFeature = '';
		if (featureAsString.contains('Feature:'))
		{
			beforeFeature = featureAsString.substringBefore('Feature:');
		}
		tags = ZUKE_TagParser.parseTags(beforeFeature);
	}

	@testVisible private void extractBackground()
	{
		if (featureAsString.contains('Background:'))
		{
			String afterBackground = featureAsString.substringAfter('Background:');
			// Background ends at the first Scenario: or Scenario Outline:
			String bgBody = afterBackground;
			if (bgBody.contains(ZUKE_Scenario.SCENARIO_KEYWORD))
			{
				bgBody = bgBody.substringBefore(ZUKE_Scenario.SCENARIO_KEYWORD);
			}
			if (bgBody.contains(ZUKE_ScenarioOutline.SCENARIO_OUTLINE_KEYWORD))
			{
				String beforeOutline = bgBody.substringBefore(ZUKE_ScenarioOutline.SCENARIO_OUTLINE_KEYWORD);
				if (beforeOutline.length() < bgBody.length())
				{
					bgBody = beforeOutline;
				}
			}
			backgroundAsString = bgBody.trim();
		}
	}

	@testVisible private void buildScenarioList()
	{
		if (String.isNotBlank(featureAsString))
		{
			Integer totalCount = getScenarioCount() + getScenarioOutlineCount();
			if (totalCount > 0)
			{
				buildScenarioListFromSections();
			}
			else
			{
				throw new ZUKE_IncompleteFeatureException('Feature named "' + name + '" requires at least one Scenario or Scenario Outline. Feature As String =  ' + featureAsString);
			}
		}
		else
		{
			throw new ZUKE_IncompleteFeatureException('Feature named "' + name + '" must not be blank.');
		}
	}

	@testVisible private void buildScenarioListFromSections()
	{
		scenarioList = new List<ZUKE_Scenario>();
		List<ZUKE_FeatureSection> sections = ZUKE_FeatureParser.parseSections(featureAsString);

		for (ZUKE_FeatureSection section : sections)
		{
			if (section.isScenarioOutline)
			{
				// Expand Scenario Outline into multiple scenarios
				ZUKE_ScenarioOutline outline = new ZUKE_ScenarioOutline(section.body);
				List<String> expandedScenarios = outline.expandToScenarioStrings();
				for (String expandedScenario : expandedScenarios)
				{
					String scenarioWithBackground = prependBackground(expandedScenario);
					ZUKE_Scenario scenario = new ZUKE_Scenario(this, scenarioWithBackground);
					scenario.setTags(section.tags);
					scenarioList.add(scenario);
				}
			}
			else
			{
				String scenarioWithBackground = prependBackground(section.body);
				ZUKE_Scenario scenario = new ZUKE_Scenario(this, scenarioWithBackground);
				scenario.setTags(section.tags);
				addToScenarioList(scenario);
			}
		}
	}

	@testVisible private String prependBackground(String scenarioBody)
	{
		if (String.isBlank(backgroundAsString)) { return scenarioBody; }

		// Find the first step keyword in the scenario body
		String firstKeyword = null;
		Integer firstKeywordIndex = -1;

		for (String keyword : new List<String>{ 'Given ', 'When ', 'Then ' })
		{
			Integer idx = scenarioBody.indexOf(keyword);
			if (idx >= 0 && (firstKeywordIndex < 0 || idx < firstKeywordIndex))
			{
				firstKeywordIndex = idx;
				firstKeyword = keyword;
			}
		}

		if (firstKeywordIndex < 0) { return scenarioBody; }

		// Insert background steps (as Given) before the first step
		String namePart = scenarioBody.substring(0, firstKeywordIndex);
		String stepsPart = scenarioBody.substring(firstKeywordIndex);

		// Determine if background steps need "Given" prefix or "And" prefix
		String backgroundSteps = backgroundAsString;
		if (!backgroundSteps.startsWith('Given '))
		{
			backgroundSteps = 'Given ' + backgroundSteps;
		}

		// If the scenario already starts with "Given", change it to "And"
		if (stepsPart.startsWith('Given '))
		{
			stepsPart = 'And ' + stepsPart.substring(6);
		}

		return namePart + backgroundSteps + '\n' + stepsPart;
	}

	@testVisible private virtual void addToScenarioList(String scenarioString)
	{
		scenarioList.add(new ZUKE_Scenario(this, scenarioString));
	}

	@testVisible private void addToScenarioList(ZUKE_Scenario scenario)
	{
		scenarioList.add(scenario);
	}

	@testVisible private Integer getScenarioOutlineCount() { return featureAsString.countMatches(ZUKE_ScenarioOutline.SCENARIO_OUTLINE_KEYWORD); }
	@testVisible private Integer getScenarioCount()
	{
		// "Scenario:" appears inside "Scenario Outline:", so subtract outline count
		return featureAsString.countMatches(ZUKE_Scenario.SCENARIO_KEYWORD) - getScenarioOutlineCount();
	}


}
