using Xunit;
using RestSharp;
using System.Threading.Tasks;

public class ApiTests
{
    private readonly string baseUrl = Environment.GetEnvironmentVariable("E2E_API_URL") ?? "http://backend:3000";

        [Fact]
        public async Task HealthEndpoint_ShouldReturnOk()
        {
            var client = new RestClient(baseUrl);
            var response = await client.ExecuteGetAsync(new RestRequest("/health"));
            Assert.True(response.IsSuccessful, $"API no respondió correctamente: {response.StatusCode}");
        }
}
