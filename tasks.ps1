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
        }
        else {
            $mark = " "
        }
        Write-Host "[$($mark)] $($task.Id). $($task.Title)"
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

function Display-Tasks {
    if (-not (Test-Path $savedFile)) {
        return @()
    }
    $text = Get-Content -Path $savedFile -Raw
    if (([string]::IsNullOrWhiteSpace($text))) {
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
    Write-Host $tasks
    $ask = Read-Host "Select the story you would like to delete (as a number)"
    $target = $tasks[$ask]
    $confirm = Read-Host "Would you like to delete $($target.Id) (y/n)" 
    if ($confirm -eq "y") {
        $tasks = @($tasks | Where-Object {$_.id -ne $target.id})
        Display-Tasks
    }
}

#main task array for now
$tasks = @()
$running = $true

while ($running -eq $true) {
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
        }
        "2" {
            $title = Read-Host "Enter a title for your new task"
            $tasks = @(Add-Task -tasks $tasks -title $title)
            Write-Host "Added" -ForegroundColor Green
        }
        "3" {
            Save-Tasks -tasks $tasks
            Write-Host "Saved"
        }
        "4" {
            $tasks = @(Display-Tasks)
        }
        default {
            Write-Host "Not an option!"
        }
        "5" {
            $number = Read-Host "Enter the task number which is now complete"
            Complete-Task -tasks $tasks -number $number
            if ($result) {
                Write-Host "Completed" -ForegroundColor Green
            }
            else {
                Write-Host "Failed" -ForegroundColor Red
            }
        }
        "6" {
            Remove-Tasks -tasks $tasks -target $target
        }

    }
}