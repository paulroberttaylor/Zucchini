public class ZUKE_FeatureSection
{
	public String body;
	public Boolean isScenarioOutline;
	public List<String> tags;

	public ZUKE_FeatureSection(String body, Boolean isScenarioOutline, List<String> tags)
	{
		this.body = body;
		this.isScenarioOutline = isScenarioOutline;
		this.tags = (tags != null) ? tags : new List<String>();
	}
}
