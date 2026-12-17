#showing tasks
function Show-Tasks {
    param (
        $tasks
    )
    if ($tasks.count -eq 0) {
        Write-Host "No tasks yet"
        return
    }
    Write-Host "Your tasks: " -ForegroundColor DarkBlue
    foreach ($task in $tasks) {
        if ($task.Done -eq $True) {
            $mark = "x"
            $color = "DarkGray"
        }
        else {
            $mark = " "
            $color = "White"
        }
        Write-Host "[$($mark)]" -NoNewLine -ForegroundColor $color
        Write-Host "$($task.Id). $($task.Title)"
    }
}

#add task function
function Add-Task {
    param (
        $tasks,
        $title
    )
    if ($tasks.count -eq 0) {
        $newId = 1
    }
    else {
        $newId = ($tasks | Measure-Object -Property Id -Maximum).Maximum + 1
    }
    $newTask = @([PSCustomObject]@{Id = $newId; Title = $title; Done = $false})
    $tasks += $newTask
    return $tasks
}

#saving and loading tasks
$savedFile = Join-Path $PSScriptRoot "savedTasks.json"

function Save-Tasks {
    param (
        $tasks
    )
    try {
        $text = ConvertTo-Json -InputObject $tasks
        $text | Set-Content -Path $savedFile -ErrorAction Stop
    }
    catch {
        Write-Host "Failed to save. Check file status" -ForegroundColor Red
    }
}

function Get-Tasks {
    if (-not (Test-Path $savedFile)) {
        return @()
    }
    try {
        $text = Get-Content -Path $savedFile -Raw -ErrorAction Stop
        if (([string]::IsNullOrWhiteSpace($text))) {
            Write-Host "No tasks saved!"
            return @()
        }
        return @($text | ConvertFrom-Json)
    }
    catch {
        Write-Host "Failed to load file. Check for corruption" -ForegroundColor Red
        return @()
    }
}

#completing tasks
function Complete-Task {
    param (
        $tasks,
        $number
    )
    $target = $tasks | Where-Object {$_.Id -eq $number}
    if ($null -eq $target) {
        return $false
    }
    $target.Done = -not $target.Done
    return $true
}

#Removing tasks
function Remove-Tasks {
    param (
        $tasks,
        $target
    )
    if ($tasks.Count -eq 0) {
        Write-Host "No tasks found"
        return $tasks
    }
    Show-Tasks -tasks $tasks
    $ask = Read-Host "Select the story you would like to delete (as a number)"
    try {
        $number = [int]$ask
    }
    catch {
        Write-Host "Please enter a valid number" -ForegroundColor Red
        Read-Host "Press enter to go back"
        return $tasks
    }
    $target = $tasks | Where-Object {$_.Id -eq $number}
    if ($null -eq $target) {
        Write-Host "No task found!"
        return $tasks
    }
    $confirm = Read-Host "Would you like to delete $($target.Id) (y/n)" 
    if ($confirm -eq "y") {
        $tasks = @($tasks | Where-Object {$_.id -ne $target.id})
    }
    return $tasks
}

#editing tasks
function Edit-Task {
    param (
    $tasks,
    $target
    )
    if ($tasks.count -eq 0) {
        Write-Host "No tasks found yet!"
        return $tasks
    }
    Show-Tasks -tasks $tasks
    $ask = Read-Host "Enter the number of the task you would like to edit"
    try {
        $number = [int]$ask
    }
    catch {
        Write-Host "Please enter a valid number"
        Read-Host "Press enter to return"
        return $tasks
    }
    $target = $tasks | Where-Object {$_.Id -eq $number}
    if ($null -eq $target) {
        Write-Host "No task found!"
        return $tasks
    }
    $editContent = Read-Host "Enter the name of the new task"
    if ([string]::IsNullOrWhiteSpace($target.title)) {
        Write-Host "Invalid task name"
        return $tasks
    }
    else{
        $target.title = "$($editContent)"
        if ($target.title -eq $editContent) {
            Write-Host "Saved" -ForegroundColor DarkGreen
            return $tasks
        }
        else {
            Write-Host "Error" -ForegroundColor Red
            return $tasks
        }
    }
    
}

#clearing complete tasks function 
function Clear-CompleteTasks {
    param (
        $tasks
    )
    if ($null -eq @(tasks | Where-Object {$_.Done -eq $true}).Count)
    {
        $confirm = Read-Host "Are you sure that you want to clear completed tasks? (y/n)"
        if ($confirm -eq "y") {
            $tasks = @($tasks | Where-Object {$_.Done -ne $true})
            return $tasks
        }
        elseif ($confirm -eq "n") {
            Write-Host "Canceled" -ForegroundColor DarkYellow
            return $tasks
        }
        else {
            Write-Host "Cancelled as input was not applicable" -ForegroundColor Red
            return $tasks
        }
    }
    else {
        Write-Host "No completed tasks found!" -ForegroundColor
        return $tasks
    }
    
}

function Copy-Task {
    param (
        $tasks,
        $number
    )
    if ($tasks.count -eq 0){
        Write-Host "No tasks yet!"
        Read-Host "Press enter to return to the main menu"
        return $tasks
    }
    Show-Tasks -tasks $tasks
    $ask = Read-Host "Enter the number of the task you would like to duplicate?"
    try {
        $number = [int]$ask
    }
    catch {
        Write-Host "Please enter a valid number!"
        Read-Host "Press enter to return to the main menu"
        return $tasks
    }
    $target = ($tasks | Where-Object {$_.Id -eq $number})
    if ($null -eq $target) {
        Write-Host "No task found!"
        Read-Host "Press enter to return to the main menu"
        return $tasks
    }
    else {
        Add-Task -tasks $tasks -title $target.title
        Write-Host "Duplicated!" -ForegroundColor Green
    }
}

function Edit-TaskOrder {
    param (
        $tasks,
        $number
    )
    if ($tasks.count -eq 0 -or $tasks.count -lt 2) {
        Write-Host "Not enough tasks to complete action!"
        Read-Host "Press enter to return"
        return $tasks
    }
    Show-Tasks -tasks $tasks
    $ask = Read-Host "Enter the number of the task you would like to edit the order of: "
    try {
        $number = [int]$ask
    }
    catch {
        Write-Host "Please enter a valid number! "
        Read-Host "Please enter to return to the main menu: "
        return $tasks
    }
    $target = ($tasks | Where-Object {$_.Id -eq $number})
    if ($null -eq $target) {
        Write-Host "Please enter a valid number! "
        Read-Host "Press enter to return to the main menu: "
        return $tasks
    }
    $move = Read-Host "Would you like to move the task up or down? "
    if ($move -eq "up") {
        $toBeMoved = ($tasks | Where-Object {$_.Id -eq ($number + 1)})
        $toBeMoved.Id = ($toBeMoved - 1)
        $target.Id = ($toBeMoved + 1)
        return $tasks
    }
    if ($move -eq "down") {
        $toBeMoved = ($tasks | Where-Object {$_.Id -eq ($number - 1)})
        $toBeMoved.Id = ($toBeMoved + 1)
        $target.Id = ($target.Id - 1)
        return $tasks
    }
}

#main menu function
function Show-MainMenu {
    param (
        $rows
    )
    $rows = @(
        [PSCustomObject]@{Number = "0."; Does = "Quit"}
        [PSCustomObject]@{Number = "1."; Does = "Show Tasks"}
        [PSCustomObject]@{Number = "2."; Does = "Add a task"}
        [PSCustomObject]@{Number = "3."; Does = "Save tasks"}
        [PSCustomObject]@{Number = "4."; Does = "Load saved tasks"}
        [PSCustomObject]@{Number = "5."; Does = "Complete a task"}
        [PSCustomObject]@{Number = "6."; Does = "Delete a task"}
        [PSCustomObject]@{Number = "7."; Does = "Edit a task"}
        [PSCustomObject]@{Number = "8."; Does = "Clear completed tasks"}
        [PSCustomObject]@{Number = "9."; Does = "Duplicate a task"}
        [PSCustomObject]@{Number = "10."; Does = "Edit task order"}
    )
    Clear-Host
    $stat = ($tasks | Where-Object {$_.Done -eq $true}).Count
    Write-Host "Welcome to Task-TTY" -ForegroundColor DarkYellow -NoNewline
    Write-Host " You have completed $($stat) tasks!" -ForegroundColor DarkGreen
    foreach ($row in $rows){
        Write-Host ("{0,-4} {1}" -f $row.Number, $row.Does)
    }
    Show-Tasks -tasks $tasks
}

#main task array for now
$tasks = @()
$running = $true

while ($running -eq $true) {
    Show-MainMenu -rows $rows
    $choice = Read-Host "Enter a number to start"
    switch ($choice) {
        "0" {
            $running = $false
        }
        "1" {
            Show-Tasks -tasks $tasks
            Read-Host "Press any character to return to the main menu"
        }
        "2" {
            $title = Read-Host "Enter a title for your new task"
            $tasks = @(Add-Task -tasks $tasks -title $title)
            Write-Host "Added" -ForegroundColor Green
            Read-Host "Press any character to go to the main menu"
        }
        "3" {
            Save-Tasks -tasks $tasks
            Write-Host "Saved"
            Read-Host "Press enter to go to the main menu"
        }
        "4" {
            $tasks = @(Get-Tasks)
            Show-Tasks -tasks $tasks
            Read-Host "Enter any character to go to the main menu"
        }
        default {
            Write-Host "Not an option!"
            Read-Host "Press a character to go to the main menu"
        }
        "5" {
            if ($tasks.count -eq 0) {
                Write-Host "No tasks yet"
                Read-Host "Press any key to continue"
                continue
            }
            Show-tasks -tasks $tasks
            $number = Read-Host "Enter the task number which is now complete"
            try {
                $confirm = [int]$number
            }
            catch {
                Write-Host "Invalid input"
                Read-Host "Enter any character to continue"
                continue
            }
            $result = Complete-Task -tasks $tasks -number $confirm
            if ($result) {
                Write-Host "Completed" -ForegroundColor Green
            }
            else {
                Write-Host "Failed, no task with that id" -ForegroundColor Red
            }
            Read-Host "Press any character to go to the main menu"
        }
        "6" {
            $tasks = @(Remove-Tasks -tasks $tasks)
            Read-Host "Press any character to go to the main menu"
        }
        "7" {
            $tasks = @(Edit-Task -tasks $tasks)
            Read-Host "Press any character to go to the main menu"
        }
        "8" {
            $tasks = @(Clear-CompleteTasks -tasks $tasks)
            Read-Host "Press any character to go to the main menu"
        }
        "9" {
            $tasks = @(Copy-Task -tasks $tasks)
            Read-Host "Press any character to go to the main menu"
        }
        "10" {
            $tasks = @(Edit-TaskOrder -tasks $tasks)
            Read-Host "Press enter to return to the main menu"
        }
    }
}