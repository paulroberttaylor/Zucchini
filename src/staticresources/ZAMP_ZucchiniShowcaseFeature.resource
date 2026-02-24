@showcase @demo
Feature: Zucchini Showcase
	This feature file demonstrates all the new Gherkin capabilities added
	to the Zucchini BDD framework, including Scenario Outlines, Data Tables,
	Doc Strings, Backgrounds, and Tags.

	Background:
		Given the zucchini garden is initialized

	@smoke
	Scenario: Basic zucchini counting
		Given There are 10 zucchini in the garden
		When I count the zucchini
		Then I should count 10 zucchini

	@smoke @parameterized
	Scenario Outline: Eating different amounts of zucchini
		Given There are <start> zucchini in the garden
		When I eat <eat> zucchini
		Then I should have <remaining> zucchini left

	Examples:
		| start | eat | remaining |
		| 12    | 5   | 7         |
		| 20    | 3   | 17        |
		| 100   | 50  | 50        |

	@data-table
	Scenario: Creating zucchini from a list
		Given the following zucchini varieties exist:
			| name       | color  | size   |
			| Black Jack | green  | medium |
			| Gold Rush  | yellow | small  |
			| Cocozelle  | green  | large  |
		When I plant all varieties
		Then the garden should have 3 varieties

	@doc-string
	Scenario: Documenting zucchini recipe
		Given I have a recipe:
			"""
			Zucchini Bread Recipe:
			1. Grate 2 cups of zucchini
			2. Mix with flour, sugar, and eggs
			3. Bake at 350F for 60 minutes
			"""
		When I save the recipe
		Then the recipe should be stored

	@regression
	Scenario: Verify garden state after operations
		Given There are 5 zucchini in the garden
		And the weather is sunny
		When I water the garden
		But I do not fertilize
		Then the zucchini should be healthy
