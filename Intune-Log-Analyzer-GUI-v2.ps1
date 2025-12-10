# Intune Log Analyzer - WPF GUI Application (Revamped)
# Analyzes Microsoft Intune/MDM logs with filtering and browsing capabilities

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms

# XAML Definition
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Intune Log Analyzer" Height="800" Width="1400" WindowStartupLocation="CenterScreen">
    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="Margin" Value="5"/>
            <Setter Property="Padding" Value="10,5"/>
            <Setter Property="Background" Value="#0078D4"/>
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
        </Style>
        <Style TargetType="TextBox">
            <Setter Property="Margin" Value="5"/>
            <Setter Property="Padding" Value="5"/>
        </Style>
        <Style TargetType="ComboBox">
            <Setter Property="Margin" Value="5"/>
            <Setter Property="Padding" Value="5"/>
        </Style>
        <Style TargetType="DataGrid">
            <Setter Property="AutoGenerateColumns" Value="False"/>
            <Setter Property="IsReadOnly" Value="True"/>
            <Setter Property="AlternatingRowBackground" Value="#F5F5F5"/>
            <Setter Property="RowBackground" Value="White"/>
            <Setter Property="GridLinesVisibility" Value="None"/>
            <Setter Property="HeadersVisibility" Value="Column"/>
            <Setter Property="SelectionMode" Value="Single"/>
            <Setter Property="SelectionUnit" Value="FullRow"/>
        </Style>
        
        <!-- Converter for row highlighting -->
        <Style x:Key="HighlightRowStyle" TargetType="DataGridRow">
            <Style.Triggers>
                <DataTrigger Binding="{Binding Type}" Value="Error">
                    <Setter Property="Background" Value="#FFE6E6"/>
                    <Setter Property="Foreground" Value="#D13438"/>
                </DataTrigger>
                <DataTrigger Binding="{Binding Type}" Value="Warning">
                    <Setter Property="Background" Value="#FFF4E6"/>
                    <Setter Property="Foreground" Value="#FF8C00"/>
                </DataTrigger>
            </Style.Triggers>
        </Style>
        
        <Style x:Key="ScriptRowStyle" TargetType="DataGridRow">
            <Style.Triggers>
                <DataTrigger Binding="{Binding Status}" Value="Failed">
                    <Setter Property="Background" Value="#FFE6E6"/>
                    <Setter Property="Foreground" Value="#D13438"/>
                </DataTrigger>
            </Style.Triggers>
        </Style>
    </Window.Resources>
    
    <Grid>
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        
        <!-- Header -->
        <Border Grid.Row="0" Background="#0078D4" Padding="15">
            <StackPanel>
                <TextBlock Text="Intune Management Extension Log Analyzer" FontSize="24" FontWeight="Bold" Foreground="White"/>
                <TextBlock Name="DeviceInfoText" Text="No logs loaded" FontSize="12" Foreground="White" Margin="0,5,0,0"/>
            </StackPanel>
        </Border>
        
        <!-- File Selection -->
        <Border Grid.Row="1" BorderBrush="#E0E0E0" BorderThickness="0,0,0,1" Padding="10" Background="White">
            <Grid>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="Auto"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="Auto"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                
                <TextBlock Grid.Column="0" Text="Log Folder:" VerticalAlignment="Center" Margin="5" FontWeight="SemiBold"/>
                <TextBox Grid.Column="1" Name="LogPathTextBox" IsReadOnly="True" Background="#F5F5F5"/>
                <Button Grid.Column="2" Name="BrowseButton" Content="Browse..." Width="100"/>
                <Button Grid.Column="3" Name="LoadButton" Content="Load Logs" Width="100"/>
            </Grid>
        </Border>
        
        <!-- Filter Panel -->
        <Border Grid.Row="2" BorderBrush="#E0E0E0" BorderThickness="0,0,0,1" Padding="10" Background="#FAFAFA">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>
                
                <!-- First Row of Filters -->
                <Grid Grid.Row="0">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="200"/>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="200"/>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    
                    <TextBlock Grid.Column="0" Text="Log File:" VerticalAlignment="Center" Margin="5" FontWeight="SemiBold"/>
                    <ComboBox Grid.Column="1" Name="LogFileComboBox"/>
                    
                    <TextBlock Grid.Column="2" Text="Log Type:" VerticalAlignment="Center" Margin="5" FontWeight="SemiBold"/>
                    <ComboBox Grid.Column="3" Name="LogTypeComboBox" SelectedIndex="0">
                        <ComboBoxItem Content="All"/>
                        <ComboBoxItem Content="Errors Only"/>
                        <ComboBoxItem Content="Warnings Only"/>
                        <ComboBoxItem Content="Info Only"/>
                    </ComboBox>
                    
                    <TextBlock Grid.Column="4" Text="Search:" VerticalAlignment="Center" Margin="5" FontWeight="SemiBold"/>
                    <TextBox Grid.Column="5" Name="SearchTextBox"/>
                    
                    <Button Grid.Column="6" Name="ApplyFilterButton" Content="Apply Filter" Width="100"/>
                </Grid>
                
                <!-- Second Row - Quick Filters -->
                <StackPanel Grid.Row="1" Orientation="Horizontal" Margin="0,5,0,0">
                    <TextBlock Text="Quick Filters:" VerticalAlignment="Center" Margin="5" FontWeight="SemiBold"/>
                    <Button Name="ShowAppsButton" Content="Applications" Width="100" Background="#107C10"/>
                    <Button Name="ShowScriptsButton" Content="Scripts" Width="100" Background="#107C10"/>
                    <Button Name="ShowErrorsButton" Content="Errors" Width="100" Background="#D13438"/>
                    <Button Name="ShowWarningsButton" Content="Warnings" Width="100" Background="#FF8C00"/>
                    <Button Name="ClearFilterButton" Content="Clear All" Width="100" Background="#666666"/>
                    <Button Name="ExportButton" Content="Export to HTML" Width="120" Background="#8764B8"/>
                </StackPanel>
            </Grid>
        </Border>
        
        <!-- Main Content Area with Tabs -->
        <TabControl Grid.Row="3" Margin="10" Name="MainTabControl">
            <TabItem Header="All Logs">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="200"/>
                    </Grid.RowDefinitions>
                    
                    <DataGrid Grid.Row="0" Name="LogDataGrid" Margin="5" RowStyle="{StaticResource HighlightRowStyle}">
                        <DataGrid.Columns>
                            <DataGridTextColumn Header="DateTime" Binding="{Binding DateTime}" Width="150"/>
                            <DataGridTextColumn Header="Type" Binding="{Binding Type}" Width="80"/>
                            <DataGridTextColumn Header="Component" Binding="{Binding Component}" Width="200"/>
                            <DataGridTextColumn Header="Message" Binding="{Binding Message}" Width="*"/>
                            <DataGridTextColumn Header="LogFile" Binding="{Binding LogFile}" Width="150"/>
                        </DataGrid.Columns>
                    </DataGrid>
                    
                    <GroupBox Grid.Row="1" Header="Selected Entry Details" Margin="5">
                        <ScrollViewer>
                            <TextBox Name="DetailTextBox" TextWrapping="Wrap" IsReadOnly="True" 
                                     Background="#F5F5F5" BorderThickness="0" FontFamily="Consolas"/>
                        </ScrollViewer>
                    </GroupBox>
                </Grid>
            </TabItem>
            
            <TabItem Header="Applications">
                <DataGrid Name="AppsDataGrid" Margin="5" AutoGenerateColumns="True"/>
            </TabItem>
            
            <TabItem Header="Script Executions">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    
                    <DataGrid Grid.Row="0" Name="ScriptsDataGrid" Margin="5" RowStyle="{StaticResource ScriptRowStyle}">
                        <DataGrid.Columns>
                            <DataGridTextColumn Header="Timestamp" Binding="{Binding Timestamp}" Width="150"/>
                            <DataGridTextColumn Header="Type" Binding="{Binding Type}" Width="100"/>
                            <DataGridTextColumn Header="Status" Binding="{Binding Status}" Width="100"/>
                            <DataGridTextColumn Header="Exit Code" Binding="{Binding ExitCode}" Width="80"/>
                            <DataGridTextColumn Header="Path" Binding="{Binding Path}" Width="*"/>
                        </DataGrid.Columns>
                    </DataGrid>
                    
                    <StackPanel Grid.Row="1" Orientation="Horizontal" Margin="10" HorizontalAlignment="Right">
                        <TextBlock Name="ScriptStatsText" VerticalAlignment="Center" Margin="10,0"/>
                    </StackPanel>
                </Grid>
            </TabItem>
            
            <TabItem Header="Summary">
                <ScrollViewer>
                    <StackPanel Margin="20">
                        <TextBlock Text="Device Information" FontSize="18" FontWeight="Bold" Margin="0,0,0,10"/>
                        <Border BorderBrush="#E0E0E0" BorderThickness="1" Padding="15" Margin="0,0,0,20" Background="White">
                            <TextBox Name="SummaryDeviceInfo" BorderThickness="0" IsReadOnly="True" 
                                     TextWrapping="Wrap" FontFamily="Consolas" Background="Transparent"/>
                        </Border>
                        
                        <TextBlock Text="Statistics" FontSize="18" FontWeight="Bold" Margin="0,0,0,10"/>
                        <Border BorderBrush="#E0E0E0" BorderThickness="1" Padding="15" Background="White">
                            <TextBox Name="SummaryStats" BorderThickness="0" IsReadOnly="True" 
                                     TextWrapping="Wrap" FontFamily="Consolas" Background="Transparent"/>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>
        </TabControl>
        
        <!-- Status Bar -->
        <Border Grid.Row="4" Background="#F0F0F0" BorderBrush="#E0E0E0" BorderThickness="0,1,0,0" Padding="10,5">
            <Grid>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                
                <StackPanel Orientation="Horizontal">
                    <TextBlock Name="StatusText" Text="Ready" VerticalAlignment="Center"/>
                    <ProgressBar Name="LoadProgressBar" Width="200" Height="20" Margin="10,0,0,0" Visibility="Collapsed"/>
                </StackPanel>
                <TextBlock Grid.Column="1" Name="CountText" Text="0 entries" VerticalAlignment="Center" Margin="10,0,0,0" FontWeight="SemiBold"/>
            </Grid>
        </Border>
    </Grid>
</Window>
"@

# Parse XAML
$reader = New-Object System.Xml.XmlNodeReader $xaml
$Window = [Windows.Markup.XamlReader]::Load($reader)

# Get all named controls
$Controls = @{}
$xaml.SelectNodes("//*[@Name]") | ForEach-Object {
    $Controls[$_.Name] = $Window.FindName($_.Name)
}

# Global data storage
$Global:AppData = @{
    AllLogEntries = @()
    FilteredLogEntries = @()
    Analysis = @{
        DeviceInfo = @{}
        Applications = @()
        Scripts = @()
        Errors = @()
        Warnings = @()
    }
}

#region Core Functions

function Parse-IntuneLog {
    param([string]$LogFile)
    
    $entries = @()
    if (-not (Test-Path $LogFile)) { return $entries }
    
    $content = Get-Content $LogFile -Raw -ErrorAction SilentlyContinue
    if (-not $content) { return $entries }
    
    $pattern = '<!\[LOG\[(.*?)\]LOG\]!><time="(.*?)" date="(.*?)" component="(.*?)" context="(.*?)" type="(.*?)" thread="(.*?)" file="(.*?)">'
    $matches = [regex]::Matches($content, $pattern)
    
    foreach ($match in $matches) {
        try {
            $dateStr = "$($match.Groups[3].Value) $($match.Groups[2].Value)"
            $dateTime = [DateTime]::ParseExact($dateStr, "M-d-yyyy HH:mm:ss.fffffff", $null)
        } catch {
            $dateTime = $null
        }
        
        $entries += [PSCustomObject]@{
            Message = $match.Groups[1].Value
            Time = $match.Groups[2].Value
            Date = $match.Groups[3].Value
            Component = $match.Groups[4].Value
            Context = $match.Groups[5].Value
            Type = switch ($match.Groups[6].Value) {
                "1" { "Info" }
                "2" { "Warning" }
                "3" { "Error" }
                default { "Unknown" }
            }
            Thread = $match.Groups[7].Value
            LogFile = (Split-Path $LogFile -Leaf)
            DateTime = $dateTime
        }
    }
    
    return $entries
}

function Analyze-Logs {
    param($entries)
    
    $Global:AppData.Analysis = @{
        DeviceInfo = @{}
        Applications = @()
        Scripts = @()
        Errors = @()
        Warnings = @()
    }
    
    # Extract device info
    $deviceIdEntry = $entries | Where-Object { $_.Message -like "*Device Id is*" } | Select-Object -First 1
    if ($deviceIdEntry -and $deviceIdEntry.Message -match "Account ID is : ([\w-]+) Device Id is : ([\w-]+)") {
        $Global:AppData.Analysis.DeviceInfo.AccountId = $matches[1]
        $Global:AppData.Analysis.DeviceInfo.DeviceId = $matches[2]
    }
    
    $agentVersionEntry = $entries | Where-Object { $_.Message -like "Agent version is:*" } | Select-Object -First 1
    if ($agentVersionEntry -and $agentVersionEntry.Message -match "Agent version is: (.+)") {
        $Global:AppData.Analysis.DeviceInfo.AgentVersion = $matches[1]
    }
    
    $scaleUnitEntry = $entries | Where-Object { $_.Message -like "*Col3*msua*" } | Select-Object -First 1
    if ($scaleUnitEntry -and $scaleUnitEntry.Message -match '"Col3":"(msua\d+)"') {
        $Global:AppData.Analysis.DeviceInfo.ScaleUnit = $matches[1]
    }
    
    # Parse applications
    $uniqueApps = @{}
    foreach ($entry in $entries) {
        if ($entry.Message -match '"Name":"([^"]+)".*?"Version":(\d+).*?"Intent":(\d+)') {
            $appName = $matches[1]
            if (-not $uniqueApps.ContainsKey($appName)) {
                $uniqueApps[$appName] = [PSCustomObject]@{
                    Name = $appName
                    Version = $matches[2]
                    Intent = switch ($matches[3]) {
                        "1" { "Available" }
                        "3" { "Required" }
                        default { "Unknown" }
                    }
                    Timestamp = $entry.DateTime
                }
            }
        }
    }
    $Global:AppData.Analysis.Applications = $uniqueApps.Values
    
    # Parse scripts
    $scriptsList = New-Object System.Collections.ArrayList
    $scriptEntries = $entries | Where-Object { 
        $_.Message -like "*detect.ps1*" -or $_.Message -like "*remediate.ps1*"
    }
    
    foreach ($entry in $scriptEntries) {
        if ($entry.Message -match '(detect|remediate)\.ps1') {
            $scriptType = $matches[1]
            
            # Look for exit code in next few entries
            $exitCodeEntry = $entries | Where-Object {
                $_.DateTime -ne $null -and 
                $entry.DateTime -ne $null -and
                $_.DateTime -gt $entry.DateTime -and
                $_.DateTime -lt $entry.DateTime.AddSeconds(60) -and
                $_.Message -like "*exit code is*"
            } | Select-Object -First 1
            
            $exitCode = "Unknown"
            $status = "Unknown"
            if ($exitCodeEntry -and $exitCodeEntry.Message -match "exit code is (\d+)") {
                $exitCode = $matches[1]
                $status = if ($exitCode -eq "0") { "Success" } else { "Failed" }
            }
            
            $path = if ($entry.Message -match '(C:\\[^"]+\.ps1)') { $matches[1] } else { "Unknown" }
            
            [void]$scriptsList.Add([PSCustomObject]@{
                Type = $scriptType
                Timestamp = $entry.DateTime
                ExitCode = $exitCode
                Status = $status
                Path = $path
            })
        }
    }
    $Global:AppData.Analysis.Scripts = $scriptsList.ToArray()
    
    # Get errors and warnings
    $Global:AppData.Analysis.Errors = @($entries | Where-Object { $_.Type -eq "Error" })
    $Global:AppData.Analysis.Warnings = @($entries | Where-Object { $_.Type -eq "Warning" })
}

function Update-UI {
    # Update device info
    if ($Global:AppData.Analysis.DeviceInfo.Count -gt 0) {
        $deviceText = "Device: $($Global:AppData.Analysis.DeviceInfo.DeviceId) | Agent: $($Global:AppData.Analysis.DeviceInfo.AgentVersion) | Scale Unit: $($Global:AppData.Analysis.DeviceInfo.ScaleUnit)"
        $Controls.DeviceInfoText.Text = $deviceText
        
        $summaryText = ""
        $Global:AppData.Analysis.DeviceInfo.GetEnumerator() | ForEach-Object {
            $summaryText += "$($_.Key): $($_.Value)`n"
        }
        $Controls.SummaryDeviceInfo.Text = $summaryText
    }
    
    # Update applications grid
    $Controls.AppsDataGrid.ItemsSource = $Global:AppData.Analysis.Applications
    
    # Update scripts grid
    $Controls.ScriptsDataGrid.ItemsSource = $Global:AppData.Analysis.Scripts
    
    # Update script statistics
    $totalScripts = $Global:AppData.Analysis.Scripts.Count
    $successScripts = @($Global:AppData.Analysis.Scripts | Where-Object { $_.Status -eq "Success" }).Count
    $failedScripts = @($Global:AppData.Analysis.Scripts | Where-Object { $_.Status -eq "Failed" }).Count
    $Controls.ScriptStatsText.Text = "Total: $totalScripts | Success: $successScripts | Failed: $failedScripts"
    
    # Update summary stats
    $statsText = @"
Total Log Entries: $($Global:AppData.AllLogEntries.Count)
Applications Found: $($Global:AppData.Analysis.Applications.Count)
Script Executions: $($Global:AppData.Analysis.Scripts.Count)
  - Successful: $successScripts
  - Failed: $failedScripts
Errors: $($Global:AppData.Analysis.Errors.Count)
Warnings: $($Global:AppData.Analysis.Warnings.Count)
"@
    $Controls.SummaryStats.Text = $statsText
}

function Apply-Filter {
    $filtered = $Global:AppData.AllLogEntries
    
    # Filter by log file
    if ($Controls.LogFileComboBox.SelectedItem -and $Controls.LogFileComboBox.SelectedItem.Content -ne "All Files") {
        $selectedFile = $Controls.LogFileComboBox.SelectedItem.Content
        $filtered = $filtered | Where-Object { $_.LogFile -eq $selectedFile }
    }
    
    # Filter by type
    switch ($Controls.LogTypeComboBox.SelectedIndex) {
        1 { $filtered = $filtered | Where-Object { $_.Type -eq "Error" } }
        2 { $filtered = $filtered | Where-Object { $_.Type -eq "Warning" } }
        3 { $filtered = $filtered | Where-Object { $_.Type -eq "Info" } }
    }
    
    # Filter by search text
    if ($Controls.SearchTextBox.Text) {
        $searchTerm = $Controls.SearchTextBox.Text
        $filtered = $filtered | Where-Object { $_.Message -like "*$searchTerm*" }
    }
    
    $Global:AppData.FilteredLogEntries = $filtered
    $Controls.LogDataGrid.ItemsSource = $filtered
    $Controls.CountText.Text = "$($filtered.Count) entries"
}

#endregion

#region Event Handlers

$Controls.BrowseButton.Add_Click({
    $folderBrowser = New-Object System.Windows.Forms.FolderBrowserDialog
    $folderBrowser.Description = "Select folder containing Intune logs"
    $folderBrowser.SelectedPath = "C:\ProgramData\Microsoft\IntuneManagementExtension\Logs"
    
    if ($folderBrowser.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $Controls.LogPathTextBox.Text = $folderBrowser.SelectedPath
    }
})

$Controls.LoadButton.Add_Click({
    $path = $Controls.LogPathTextBox.Text
    
    if (-not $path -or -not (Test-Path $path)) {
        [System.Windows.MessageBox]::Show("Please select a valid log folder", "Error", "OK", "Error")
        return
    }
    
    # Get log files first - exclude rollover logs (those with date-time stamps like -20251210-083054.log)
    try {
        $allLogFiles = Get-ChildItem -Path $path -Filter "*.log" -ErrorAction Stop
        # Filter out rollover logs (files matching pattern: -YYYYMMDD-HHMMSS.log) and non-Intune logs
        $logFiles = $allLogFiles | Where-Object { 
            $_.Name -notmatch '-\d{8}-\d{6}\.log$' -and 
            $_.Name -ne 'WindowsUpdate.log'
        }
        
        if ($logFiles.Count -eq 0) {
            [System.Windows.MessageBox]::Show("No current log files found in folder (filtered out $($allLogFiles.Count - $logFiles.Count) logs)", "Error", "OK", "Error")
            return
        }
    }
    catch {
        [System.Windows.MessageBox]::Show("Error accessing folder: $_", "Error", "OK", "Error")
        return
    }
    
    # Disable controls
    $Controls.LoadButton.IsEnabled = $false
    $Controls.BrowseButton.IsEnabled = $false
    $Controls.LoadProgressBar.Visibility = "Visible"
    $Controls.LoadProgressBar.Maximum = $logFiles.Count
    $Controls.LoadProgressBar.Value = 0
    $Window.Cursor = [System.Windows.Input.Cursors]::Wait
    
    # Clear previous data
    $Global:AppData.AllLogEntries = @()
    
    # Create shared state
    $SyncHash = [hashtable]::Synchronized(@{
        Entries = New-Object System.Collections.ArrayList
        FileNames = New-Object System.Collections.ArrayList
        Completed = 0
        Total = $logFiles.Count
        Errors = New-Object System.Collections.ArrayList
    })
    
    # Create runspace pool for parallel processing
    $RunspacePool = [runspacefactory]::CreateRunspacePool(1, 5)
    $RunspacePool.ApartmentState = "STA"
    $RunspacePool.Open()
    
    $Jobs = @()
    
    # Create a job for each log file
    foreach ($logFile in $logFiles) {
        $PowerShell = [powershell]::Create()
        $PowerShell.RunspacePool = $RunspacePool
        
        [void]$PowerShell.AddScript({
            param($LogFilePath, $SyncHash)
            
            try {
                $entries = @()
                # Add timeout protection - skip files larger than 5MB
                $fileInfo = Get-Item $LogFilePath
                if ($fileInfo.Length -gt 5MB) {
                    $SyncHash.Errors.Add("Skipped large file: $(Split-Path $LogFilePath -Leaf) ($([math]::Round($fileInfo.Length/1MB, 2)) MB)")
                    return @{ Success = $false; Skipped = $true; FileName = (Split-Path $LogFilePath -Leaf) }
                }
                
                $content = Get-Content $LogFilePath -Raw -ErrorAction SilentlyContinue
                $fileName = Split-Path $LogFilePath -Leaf
                
                if ($content) {
                    # Try CDATA format first (Intune logs)
                    $pattern = '<!\[LOG\[(.*?)\]LOG\]!><time="(.*?)" date="(.*?)" component="(.*?)" context="(.*?)" type="(.*?)" thread="(.*?)" file="(.*?)">'
                    $regexMatches = [regex]::Matches($content, $pattern)
                    
                    if ($regexMatches.Count -gt 0) {
                        # CDATA format detected
                        foreach ($match in $regexMatches) {
                            try {
                                $dateStr = "$($match.Groups[3].Value) $($match.Groups[2].Value)"
                                $dateTime = [DateTime]::ParseExact($dateStr, "M-d-yyyy HH:mm:ss.fffffff", $null)
                            } catch {
                                $dateTime = $null
                            }
                            
                            $entries += [PSCustomObject]@{
                                Message = $match.Groups[1].Value
                                Time = $match.Groups[2].Value
                                Date = $match.Groups[3].Value
                                Component = $match.Groups[4].Value
                                Context = $match.Groups[5].Value
                                Type = switch ($match.Groups[6].Value) {
                                    "1" { "Info" }
                                    "2" { "Warning" }
                                    "3" { "Error" }
                                    default { "Unknown" }
                                }
                                Thread = $match.Groups[7].Value
                                LogFile = $fileName
                                DateTime = $dateTime
                                IsRawFormat = $false
                            }
                        }
                    }
                    else {
                        # Not CDATA format - treat as raw text (MSI logs, PSADT, app install logs)
                        $lines = $content -split "`r?`n"
                        $lineNumber = 0
                        
                        foreach ($line in $lines) {
                            $lineNumber++
                            if ([string]::IsNullOrWhiteSpace($line)) { continue }
                            
                            # Try to detect type based on keywords
                            $type = "Info"
                            if ($line -match '\b(error|fail|failed|exception)\b' -and $line -notmatch 'successfully') {
                                $type = "Error"
                            }
                            elseif ($line -match '\b(warn|warning|caution)\b') {
                                $type = "Warning"
                            }
                            
                            # Try to extract timestamp if present (common formats)
                            $dateTime = $null
                            if ($line -match '(\d{1,2}[/-]\d{1,2}[/-]\d{2,4}\s+\d{1,2}:\d{2}:\d{2})') {
                                try {
                                    $dateTime = [DateTime]::Parse($matches[1])
                                } catch { }
                            }
                            
                            $entries += [PSCustomObject]@{
                                Message = $line
                                Time = if ($dateTime) { $dateTime.ToString("HH:mm:ss") } else { "" }
                                Date = if ($dateTime) { $dateTime.ToString("M-d-yyyy") } else { "" }
                                Component = "Line $lineNumber"
                                Context = ""
                                Type = $type
                                Thread = ""
                                LogFile = $fileName
                                DateTime = $dateTime
                                IsRawFormat = $true
                            }
                        }
                        
                        if ($entries.Count -gt 0) {
                            $SyncHash.Errors.Add("$fileName - Parsed as raw text format ($($entries.Count) lines)")
                        }
                    }
                }
                
                # Add to synchronized collection
                $SyncHash.Entries.AddRange($entries)
                $SyncHash.FileNames.Add($fileName)
                
                return @{ Success = $true; Count = $entries.Count; FileName = $fileName }
            }
            catch {
                $SyncHash.Errors.Add("Error parsing $LogFilePath : $($_.Exception.Message)")
                return @{ Success = $false; Error = $_.Exception.Message; FileName = (Split-Path $LogFilePath -Leaf) }
            }
        }).AddArgument($logFile.FullName).AddArgument($SyncHash)
        
        $Jobs += [PSCustomObject]@{
            PowerShell = $PowerShell
            Handle = $PowerShell.BeginInvoke()
            FileName = $logFile.Name
        }
    }
    
    # Create timer to monitor progress
    $script:ProgressTimer = New-Object System.Windows.Threading.DispatcherTimer
    $script:ProgressTimer.Interval = [TimeSpan]::FromMilliseconds(200)
    
    # Store jobs and state in script scope
    $script:LoadJobs = $Jobs
    $script:LoadRunspacePool = $RunspacePool
    $script:LoadSyncHash = $SyncHash
    
    $script:ProgressTimer.Add_Tick({
        try {
            $completedJobs = @($script:LoadJobs | Where-Object { $_.Handle.IsCompleted })
            $completedCount = $completedJobs.Count
            
            # Update progress
            $Controls.LoadProgressBar.Value = $completedCount
            $Controls.StatusText.Text = "Loading logs... ($completedCount / $($script:LoadSyncHash.Total)) files"
            
            # Check if all jobs are complete
            if ($completedCount -eq $script:LoadJobs.Count) {
                $script:ProgressTimer.Stop()
                
                try {
                    # Collect all entries from synchronized hash
                    $Global:AppData.AllLogEntries = $script:LoadSyncHash.Entries.ToArray()
                    
                    # Populate log file combo
                    $Controls.LogFileComboBox.Items.Clear()
                    $item = New-Object System.Windows.Controls.ComboBoxItem
                    $item.Content = "All Files"
                    $Controls.LogFileComboBox.Items.Add($item) | Out-Null
                    
                    foreach ($fileName in ($script:LoadSyncHash.FileNames | Sort-Object)) {
                        $item = New-Object System.Windows.Controls.ComboBoxItem
                        $item.Content = $fileName
                        $Controls.LogFileComboBox.Items.Add($item) | Out-Null
                    }
                    $Controls.LogFileComboBox.SelectedIndex = 0
                    
                    # Create individual tabs for each log file
                    # Find the "All Logs" tab index (should be first)
                    $allLogsTabIndex = 0
                    
                    # Remove any previously created log file tabs (keep All Logs, Applications, Script Executions, Summary)
                    while ($Controls.MainTabControl.Items.Count -gt 4) {
                        $Controls.MainTabControl.Items.RemoveAt(1) # Remove after "All Logs"
                    }
                    
                    # Create a tab for each log file
                    $insertIndex = 1 # Insert after "All Logs" tab
                    foreach ($fileName in ($script:LoadSyncHash.FileNames | Sort-Object)) {
                        # Create new tab
                        $tab = New-Object System.Windows.Controls.TabItem
                        $tab.Header = $fileName.Replace('.log', '')
                        
                        # Create DataGrid for this log file
                        $grid = New-Object System.Windows.Controls.DataGrid
                        $grid.Margin = New-Object System.Windows.Thickness(5)
                        $grid.IsReadOnly = $true
                        $grid.AutoGenerateColumns = $false
                        $grid.AlternatingRowBackground = [System.Windows.Media.Brushes]::LightGray
                        $grid.GridLinesVisibility = "None"
                        $grid.Style = $Controls.LogDataGrid.Style
                        $grid.RowStyle = $Window.FindResource("HighlightRowStyle")
                        
                        # Add columns
                        $col1 = New-Object System.Windows.Controls.DataGridTextColumn
                        $col1.Header = "DateTime"
                        $col1.Binding = New-Object System.Windows.Data.Binding("DateTime")
                        $col1.Width = 150
                        $grid.Columns.Add($col1)
                        
                        $col2 = New-Object System.Windows.Controls.DataGridTextColumn
                        $col2.Header = "Type"
                        $col2.Binding = New-Object System.Windows.Data.Binding("Type")
                        $col2.Width = 80
                        $grid.Columns.Add($col2)
                        
                        $col3 = New-Object System.Windows.Controls.DataGridTextColumn
                        $col3.Header = "Component"
                        $col3.Binding = New-Object System.Windows.Data.Binding("Component")
                        $col3.Width = 200
                        $grid.Columns.Add($col3)
                        
                        $col4 = New-Object System.Windows.Controls.DataGridTextColumn
                        $col4.Header = "Message"
                        $col4.Binding = New-Object System.Windows.Data.Binding("Message")
                        $col4.Width = New-Object System.Windows.Controls.DataGridLength(1, [System.Windows.Controls.DataGridLengthUnitType]::Star)
                        $grid.Columns.Add($col4)
                        
                        # Filter entries for this log file
                        $logEntries = $Global:AppData.AllLogEntries | Where-Object { $_.LogFile -eq $fileName }
                        $grid.ItemsSource = $logEntries
                        
                        $tab.Content = $grid
                        
                        # Insert tab
                        $Controls.MainTabControl.Items.Insert($insertIndex, $tab)
                        $insertIndex++
                    }
                    
                    # Analyze and update UI
                    Analyze-Logs -entries $Global:AppData.AllLogEntries
                    Update-UI
                    Apply-Filter
                    
                    $Controls.StatusText.Text = "Loaded $($script:LoadSyncHash.Total) log file(s) with $($Global:AppData.AllLogEntries.Count) entries"
                    
                    # Show errors if any
                    if ($script:LoadSyncHash.Errors.Count -gt 0) {
                        $errorMsg = "Some errors occurred:`n" + ($script:LoadSyncHash.Errors -join "`n")
                        [System.Windows.MessageBox]::Show($errorMsg, "Loading Warnings", "OK", "Warning")
                    }
                }
                catch {
                    [System.Windows.MessageBox]::Show("Error processing logs: $_", "Error", "OK", "Error")
                    $Controls.StatusText.Text = "Error processing logs"
                }
                finally {
                    # Hide progress bar
                    $Controls.LoadProgressBar.Visibility = "Collapsed"
                    
                    # Re-enable controls
                    $Controls.LoadButton.IsEnabled = $true
                    $Controls.BrowseButton.IsEnabled = $true
                    $Window.Cursor = [System.Windows.Input.Cursors]::Arrow
                    
                    # Cleanup all jobs
                    foreach ($job in $script:LoadJobs) {
                        try {
                            $job.PowerShell.EndInvoke($job.Handle)
                            $job.PowerShell.Dispose()
                        } catch {
                            # Ignore disposal errors
                        }
                    }
                    
                    try {
                        $script:LoadRunspacePool.Close()
                        $script:LoadRunspacePool.Dispose()
                    } catch {
                        # Ignore disposal errors
                    }
                    
                    # Clear script variables
                    $script:LoadJobs = $null
                    $script:LoadRunspacePool = $null
                    $script:LoadSyncHash = $null
                }
            }
        }
        catch {
            $script:ProgressTimer.Stop()
            [System.Windows.MessageBox]::Show("Error: $_", "Error", "OK", "Error")
            $Controls.StatusText.Text = "Error during loading"
            
            # Re-enable controls
            $Controls.LoadButton.IsEnabled = $true
            $Controls.BrowseButton.IsEnabled = $true
            $Controls.LoadProgressBar.Visibility = "Collapsed"
            $Window.Cursor = [System.Windows.Input.Cursors]::Arrow
        }
    })
    
    $script:ProgressTimer.Start()
})

$Controls.ApplyFilterButton.Add_Click({ Apply-Filter })

$Controls.ShowAppsButton.Add_Click({
    $Controls.SearchTextBox.Text = "Name"
    $Controls.LogTypeComboBox.SelectedIndex = 0
    Apply-Filter
})

$Controls.ShowScriptsButton.Add_Click({
    $Controls.SearchTextBox.Text = "PowerShell"
    $Controls.LogTypeComboBox.SelectedIndex = 0
    Apply-Filter
})

$Controls.ShowErrorsButton.Add_Click({
    $Controls.SearchTextBox.Text = ""
    $Controls.LogTypeComboBox.SelectedIndex = 1
    Apply-Filter
})

$Controls.ShowWarningsButton.Add_Click({
    $Controls.SearchTextBox.Text = ""
    $Controls.LogTypeComboBox.SelectedIndex = 2
    Apply-Filter
})

$Controls.ClearFilterButton.Add_Click({
    $Controls.SearchTextBox.Text = ""
    $Controls.LogTypeComboBox.SelectedIndex = 0
    $Controls.LogFileComboBox.SelectedIndex = 0
    Apply-Filter
})

$Controls.LogDataGrid.Add_SelectionChanged({
    if ($Controls.LogDataGrid.SelectedItem) {
        $item = $Controls.LogDataGrid.SelectedItem
        $details = @"
Date/Time: $($item.DateTime)
Log File: $($item.LogFile)
Component: $($item.Component)
Type: $($item.Type)
Thread: $($item.Thread)

Message:
$($item.Message)
"@
        $Controls.DetailTextBox.Text = $details
    }
})

$Controls.ExportButton.Add_Click({
    $saveDialog = New-Object System.Windows.Forms.SaveFileDialog
    $saveDialog.Filter = "HTML files (*.html)|*.html|All files (*.*)|*.*"
    $saveDialog.FileName = "Intune-Log-Analysis-$(Get-Date -Format 'yyyyMMdd-HHmmss').html"
    $saveDialog.InitialDirectory = "C:\ProgramData\Microsoft\IntuneManagementExtension\Logs"
    
    if ($saveDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        try {
            $html = @"
<!DOCTYPE html>
<html>
<head>
    <title>Intune Log Analysis Report</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; margin: 20px; background: #f5f5f5; }
        h1 { color: #0078d4; border-bottom: 3px solid #0078d4; padding-bottom: 10px; }
        h2 { color: #106ebe; margin-top: 30px; }
        table { border-collapse: collapse; width: 100%; margin: 20px 0; background: white; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        th { background-color: #0078d4; color: white; padding: 12px; text-align: left; }
        td { padding: 10px; border-bottom: 1px solid #ddd; }
        tr:hover { background-color: #f5f5f5; }
        .info-box { background: white; padding: 15px; margin: 10px 0; border-left: 4px solid #0078d4; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .error { color: #d13438; font-weight: bold; }
        .success { color: #107c10; font-weight: bold; }
        .warning { color: #ff8c00; font-weight: bold; }
    </style>
</head>
<body>
    <h1>Intune Management Extension Log Analysis</h1>
    <p>Generated: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")</p>
    
    <h2>Device Information</h2>
    <div class="info-box">
"@
            foreach ($key in $Global:AppData.Analysis.DeviceInfo.Keys) {
                $html += "        <strong>$($key):</strong> $($Global:AppData.Analysis.DeviceInfo[$key])<br>`n"
            }
            
            $html += @"
    </div>
    
    <h2>Applications ($($Global:AppData.Analysis.Applications.Count))</h2>
    <table>
        <tr><th>Name</th><th>Intent</th><th>Version</th></tr>
"@
            foreach ($app in ($Global:AppData.Analysis.Applications | Sort-Object Name)) {
                $html += "        <tr><td>$($app.Name)</td><td>$($app.Intent)</td><td>$($app.Version)</td></tr>`n"
            }
            
            $html += @"
    </table>
    
    <h2>Script Executions ($($Global:AppData.Analysis.Scripts.Count))</h2>
    <table>
        <tr><th>Timestamp</th><th>Type</th><th>Status</th><th>Exit Code</th><th>Path</th></tr>
"@
            foreach ($script in ($Global:AppData.Analysis.Scripts | Sort-Object Timestamp)) {
                $statusClass = if ($script.Status -eq "Success") { "success" } elseif ($script.Status -eq "Failed") { "error" } else { "" }
                $html += "        <tr><td>$($script.Timestamp)</td><td>$($script.Type)</td><td class='$statusClass'>$($script.Status)</td><td>$($script.ExitCode)</td><td>$($script.Path)</td></tr>`n"
            }
            
            $html += @"
    </table>
    
    <h2>Summary</h2>
    <div class="info-box">
        <strong>Total Log Entries:</strong> $($Global:AppData.AllLogEntries.Count)<br>
        <strong>Applications:</strong> $($Global:AppData.Analysis.Applications.Count)<br>
        <strong>Script Executions:</strong> $($Global:AppData.Analysis.Scripts.Count)<br>
        <strong class="error">Errors:</strong> $($Global:AppData.Analysis.Errors.Count)<br>
        <strong class="warning">Warnings:</strong> $($Global:AppData.Analysis.Warnings.Count)<br>
    </div>
</body>
</html>
"@
            $html | Out-File -FilePath $saveDialog.FileName -Encoding UTF8
            [System.Windows.MessageBox]::Show("Report exported successfully!", "Success", "OK", "Information")
            $Controls.StatusText.Text = "Report exported to $($saveDialog.FileName)"
        }
        catch {
            [System.Windows.MessageBox]::Show("Error exporting report: $_", "Error", "OK", "Error")
        }
    }
})

#endregion

# Set default path and show window
$Controls.LogPathTextBox.Text = "C:\ProgramData\Microsoft\IntuneManagementExtension\Logs"
$Window.ShowDialog() | Out-Null
