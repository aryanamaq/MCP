using System;
using System.ComponentModel;
using System.IO;
using System.Net.Http;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using ModelContextProtocol.Server;

internal class SqlOptimizerTools
{
    private const string BaseApiUrl = "http://localhost:5000"; // Change as needed for deployment
    private const string OptimizeSqlRoute = "/optimize-sql";
    private static readonly HttpClient _httpClient = new HttpClient();

    [McpServerTool]
    [Description("Optimizes SQL. Accepts direct SQL or #filename to read from workspace.")]
    public async Task<string> OptimizeSqlAsync(
        [Description("SQL string or #filename")] string input,
        [Description("Workspace path for file lookup")] string workspacePath)
    {
    string sqlContent = await GetSqlContentAsync(input, workspacePath);
    string apiUrl = BaseApiUrl + OptimizeSqlRoute;
    string optimizedSql = await CallFlaskApiAsync(sqlContent, apiUrl);
    // Return the output as a suggestion in chat
    return $"Optimized SQL:\n\n{optimizedSql}";
    }

    private async Task<string> GetSqlContentAsync(string input, string workspacePath)
    {
        // Support both #filename and #file:filename patterns
        var match = Regex.Match(input, @"#(?:file:)?([\w\-.\\/]+)");
        if (match.Success)
        {
            string filename = match.Groups[1].Value;
            // If the filename contains a path, use as before
            if (filename.Contains("\\") || filename.Contains("/"))
            {
                string filePath = Path.Combine(workspacePath, filename);
                if (File.Exists(filePath))
                {
                    return await File.ReadAllTextAsync(filePath);
                }
            }
            else
            {
                // Search for the file recursively in the workspace
                var files = Directory.GetFiles(workspacePath, filename, SearchOption.AllDirectories);
                if (files.Length > 0)
                {
                    return await File.ReadAllTextAsync(files[0]);
                }
            }
            throw new FileNotFoundException($"File '{filename}' not found anywhere in workspace '{workspacePath}'.");
        }
        else
        {
            return input;
        }
    }

    private async Task<string> CallFlaskApiAsync(string sql, string apiUrl)
    {
        try
        {
            // Use System.Text.Json to properly serialize the request
            var requestPayload = new { sql_content = sql };
            var json = System.Text.Json.JsonSerializer.Serialize(requestPayload);
            var content = new StringContent(json, Encoding.UTF8, "application/json");
            
            var response = await _httpClient.PostAsync(apiUrl, content);
            response.EnsureSuccessStatusCode();
            var responseString = await response.Content.ReadAsStringAsync();

            using var doc = System.Text.Json.JsonDocument.Parse(responseString);
            if (doc.RootElement.TryGetProperty("optimized_result", out var optimized))
            {
                return optimized.GetString() ?? throw new Exception("Optimized result is null.");
            }
            else
            {
                throw new Exception("Optimized result not found in response.");
            }
        }
        catch (HttpRequestException ex)
        {
            throw new Exception($"Failed to connect to Flask API at {apiUrl}: {ex.Message}", ex);
        }
        catch (System.Text.Json.JsonException ex)
        {
            throw new Exception($"Failed to parse API response: {ex.Message}", ex);
        }
    }
}
