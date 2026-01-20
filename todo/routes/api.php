<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\TaskController;

Route::POST('create/categories', [CategoryController::class, 'store'])->name('categories.store');
Route::GET('/categories', [CategoryController::class, 'index'])->name('categories.index');
Route::POST('update/categories/{id}', [CategoryController::class, 'update'])->name('categories.update'); // Update
Route::POST('delete/categories/{id}', [CategoryController::class, 'destroy'])->name('categories.destroy'); // Delete

Route::POST('create/tasks', [TaskController::class, 'store'])->name('tasks.store');
Route::GET('/tasks', [TaskController::class, 'index'])->name('tasks.index');
Route::POST('update/tasks/{id}', [TaskController::class, 'update'])->name('tasks.update'); // Update
Route::POST('delete/tasks/{id}', [TaskController::class, 'destroy'])->name('tasks.destroy'); // Delete
Route::POST('update-status/tasks/{id}', [TaskController::class, 'updateStatus'])->name('tasks.updateStatus'); // Update

Route::middleware('auth:sanctum')->get('/user', function (Request $request) {
    return $request->user();
});
