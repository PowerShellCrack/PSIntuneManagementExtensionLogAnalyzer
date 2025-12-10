# Intune Management Extension Log Analyzer

A powerful WPF GUI application for analyzing Microsoft Intune Management Extension logs with advanced filtering, parallel processing, and visual error highlighting.

![Intune Log Analyzer](.images/imeloganalyzer.png)

## Features

- **Modern WPF Interface** - Clean, Microsoft-styled GUI with tabbed navigation
- **Parallel Log Processing** - Loads multiple log files simultaneously (up to 5 concurrent threads)
- **Real-time Progress** - Visual progress bar showing loading status
- **Advanced Filtering** - Filter by log file, type (Errors/Warnings/Info), and search text
- **Quick Filter Buttons** - One-click filters for Applications, Scripts, Errors, and Warnings
- **Visual Error Highlighting** - Red rows for errors/failures, yellow rows for warnings
- **Multiple Analysis Views**:
  - **Log Entries** - Detailed view of all log entries with color coding
  - **Applications** - Parsed application deployments (Name, Version, Intent)
  - **Script Executions** - Script execution tracking with status and exit codes
  - **Summary** - Device information and analysis overview
- **Export to HTML** - Generate styled HTML reports for sharing
- **Browse Folder Support** - Easily select different log directories

## Requirements

- Windows PowerShell 5.1 or PowerShell 7+
- .NET Framework with WPF support (PresentationFramework, PresentationCore, WindowsBase)

## Usage

### Running the Analyzer

```powershell
.\Intune-Log-Analyzer-GUI-v2.ps1
```

### Loading Logs

1. Click **Browse Folder** to select your Intune log directory
2. Click **Load Logs** to begin parallel processing
3. Watch the progress bar as logs load asynchronously

### Filtering Log Entries

- **Log File Dropdown** - Filter by specific log file
- **Type Filter** - Show All, Errors Only, Warnings Only, or Info Only
- **Search Text** - Filter messages containing specific text
- **Quick Filters** - Click Applications, Scripts, Errors, or Warnings for instant filtering

### Understanding the Tabs

#### Log Entries Tab
Displays all parsed log entries with columns:
- **DateTime** - When the log entry was created
- **Type** - Error (red), Warning (yellow), or Info
- **Component** - Which Intune component generated the entry
- **Message** - The log message content
- **LogFile** - Source log file name

#### Applications Tab
Shows detected application deployments:
- Application Name
- Version
- Intent (Install/Uninstall)

#### Script Executions Tab
Tracks PowerShell script execution:
- Timestamp
- Type (Detect/Remediate)
- Status (Success/Failed) - Failed scripts highlighted in red
- Exit Code
- Script Path

#### Summary Tab
Device and analysis information:
- Device ID
- Account ID
- Agent Version
- Scale Unit
- Total log entries, errors, warnings
- Application and script counts

### Exporting Results

Click **Export to HTML** to generate a comprehensive HTML report with all analysis data.

## Log Format Support

This analyzer is designed for **Microsoft Intune Management Extension** logs, which use the CDATA XML format:

```xml
<![LOG[Message text]LOG]!><time="HH:MM:SS.fff±offset" date="MM-DD-YYYY" component="ComponentName" context="" type="1" thread="1234" file="filename">
```

### Common Log Files

- `IntuneManagementExtension.log` - Main extension activity
- `AgentExecutor.log` - Agent execution details
- `AppWorkload.log` - Application deployment logs
- `HealthScripts.log` - Proactive remediation scripts
- `Sensor.log` - Endpoint analytics sensor data

## Visual Indicators

- 🔴 **Red Rows** - Errors or Failed script executions
- 🟡 **Yellow Rows** - Warnings
- ⚪ **White Rows** - Informational entries
- 🔵 **Blue Buttons** - Primary actions

## Technical Details

### Architecture
- **RunspacePool** - Parallel processing with configurable thread pool (1-5 threads)
- **Synchronized Hashtables** - Thread-safe data collection
- **DispatcherTimer** - Non-blocking UI updates every 200ms
- **WPF DataTriggers** - Conditional row styling based on log type

### Performance
- Processes ~23,000 log entries in seconds
- Non-blocking UI during heavy operations
- Memory-efficient with streaming log parser

## Troubleshooting

### App Doesn't Load Logs
- Ensure log files are in the correct CDATA format
- Check that you have read permissions on the log directory
- Verify .NET Framework WPF components are installed

### Color Highlighting Not Working
- Requires AutoGenerateColumns="False" and explicit column definitions
- DataTriggers rely on "Type" and "Status" property bindings

## License

[Include your license information here]

## Author

PowerShellCrack

## Contributing

Contributions welcome! Please submit pull requests or open issues on the GitHub repository.

---

**Note**: This tool is designed for analyzing Intune Management Extension logs for troubleshooting and monitoring purposes. It does not modify any log files or system settings.
