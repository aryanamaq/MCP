# SQL Optimizer MCP Server

An AI-powered MCP (Model Context Protocol) server that optimizes SQL queries using a Flask API backend. This server can be easily integrated into VS Code or Visual Studio to provide SQL optimization capabilities through GitHub Copilot Chat.

## Features

- 🚀 **AI-Powered SQL Optimization**: Leverages CrewAI and OpenAI to optimize SQL queries
- 📁 **File Reference Support**: Use `#filename` to optimize SQL from workspace files
- 🔧 **Direct SQL Input**: Paste SQL queries directly for optimization
- 🌐 **Flask API Backend**: Powered by a Python Flask API for processing
- 📦 **Easy Installation**: Available as a NuGet package

## How It Works
## How It Works

The MCP server is built as a self-contained application and does not require the .NET runtime to be installed on the target machine.
However, since it is self-contained, it must be built for each target platform separately.
By default, the template is configured to build for:
* `win-x64`
* `win-arm64`
* `osx-arm64`
* `linux-x64`
* `linux-arm64`
* `linux-musl-x64`

## Prerequisites

- Flask API running at `http://localhost:5000` (or configure your own URL)
- VS Code or Visual Studio with MCP support
- GitHub Copilot Chat

## Checklist before publishing to NuGet.org

- [x] Update the package metadata in the .csproj file
- [x] Update `.mcp/server.json` with correct package information
- [ ] Test the MCP server locally using the steps below
- [ ] Create a GitHub repository at `https://github.com/aryananuj/SqlOptimizerMcpServer`
- [ ] Set up Flask API and document the endpoint
- [ ] Pack the project using `dotnet pack`
- [ ] Publish to NuGet.org

The `bin/Release` directory will contain the package file (.nupkg), which can be [published to NuGet.org](https://learn.microsoft.com/nuget/nuget-org/publish-a-package).

## Developing locally

To test this MCP server from source code (locally) without using a built MCP server package, you can configure your IDE to run the project directly using `dotnet run`.

```json
{
  "servers": {
    "SqlOptimizerMcpServer": {
      "type": "stdio",
      "command": "dotnet",
      "args": [
        "run",
        "--project",
        "<PATH TO PROJECT DIRECTORY>"
      ]
    }
  }
}
```

## Testing the MCP Server

Once configured, you can test the MCP server with the following tools:

### SQL Optimizer Tool
The SQL optimizer tool allows you to optimize SQL queries using an AI-powered Flask API. You can use it in two ways:

1. **Direct SQL input**: `Optimize this SQL: SELECT * FROM users WHERE id = 1`
2. **File reference**: `Optimize SQL from #myquery.sql` (where `myquery.sql` is in your workspace)

**Requirements:**
- The Flask API must be running at `http://localhost:5000` (or update the `BaseApiUrl` constant in `SqlOptimizerTools.cs`)
- You must provide the workspace path where SQL files are located

**Example usage:**
- "Optimize this SQL query: SELECT * FROM orders WHERE status = 'pending'"
- "Optimize the SQL in #database/queries/complex_query.sql"

The tool will return the optimized SQL from the Flask API backend.

## Publishing to NuGet.org

1. Run `dotnet pack -c Release` to create the NuGet package
2. Publish to NuGet.org with `dotnet nuget push bin/Release/*.nupkg --api-key <your-api-key> --source https://api.nuget.org/v3/index.json`

## Using the MCP Server from NuGet.org

Once the MCP server package is published to NuGet.org, you can configure it in your preferred IDE. Both VS Code and Visual Studio use the `dnx` command to download and install the MCP server package from NuGet.org.

- **VS Code**: Create a `<WORKSPACE DIRECTORY>/.vscode/mcp.json` file
- **Visual Studio**: Create a `<SOLUTION DIRECTORY>\.mcp.json` file

For both VS Code and Visual Studio, the configuration file uses the following server definition:

```json
{
  "servers": {
    "SqlOptimizerMcpServer": {
      "type": "stdio",
      "command": "dnx",
      "args": [
        "AryanAnuj.SqlOptimizerMcpServer",
        "--version",
        "1.0.0",
        "--yes"
      ]
    }
  }
}
```

## More information

.NET MCP servers use the [ModelContextProtocol](https://www.nuget.org/packages/ModelContextProtocol) C# SDK. For more information about MCP:

- [Official Documentation](https://modelcontextprotocol.io/)
- [Protocol Specification](https://spec.modelcontextprotocol.io/)
- [GitHub Organization](https://github.com/modelcontextprotocol)

Refer to the VS Code or Visual Studio documentation for more information on configuring and using MCP servers:

- [Use MCP servers in VS Code (Preview)](https://code.visualstudio.com/docs/copilot/chat/mcp-servers)
- [Use MCP servers in Visual Studio (Preview)](https://learn.microsoft.com/visualstudio/ide/mcp-servers)
