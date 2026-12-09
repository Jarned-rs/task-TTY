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
    $text = ConvertTo-Json -InputObject $tasks
    $text | Set-Content -Path $savedFile
}

function Get-Tasks {
    if (-not (Test-Path $savedFile)) {
        return @()
    }
    $text = Get-Content -Path $savedFile -Raw
    if (([string]::IsNullOrWhiteSpace($text))) {
        Write-Host "No tasks saved!"
        return @()
    }
    return @($text | ConvertFrom-Json)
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

#main task array for now
$tasks = @()
$running = $true

while ($running -eq $true) {
    Clear-Host
    Write-Host "Welcome to task-TTY!"
    Write-Host "0. Quit"
    Write-Host "1. Show Tasks"
    Write-Host "2. Add a task"
    Write-Host "3. Save tasks"
    Write-Host "4. Load saved tasks"
    Write-Host "5. Complete a Task"
    Write-Host "6. Delete a task"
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
                continue
            }
            Show-tasks -tasks $tasks
            $number = Read-Host "Enter the task number which is now complete"
            try {
                $confirm = [int]$number
            }
            catch {
                Write-Host "Invalid input"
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

    }
}