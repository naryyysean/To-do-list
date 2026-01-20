<?php

namespace App\Http\Controllers;

use App\Models\Task;
use Illuminate\Http\Request;

class TaskController extends BaseController
{
    /**
     * Display a listing of tasks.
     */
    public function index(Request $request)
    {
        try {
            // Get optional filters from query params
            $startDate = $request->query('start_date'); // e.g., ?start_date=2026-01-18
            $status    = $request->query('status');     // e.g., ?status=completed

            $tasks = Task::select('id', 'title', 'start_date', 'end_date', 'status', 'category_id')
                ->with(['category' => function($query) {
                    $query->select('id', 'title');
                }])
                ->when($startDate, function ($query, $startDate) {
                    $query->whereDate('start_date', $startDate);
                })
                ->when($request->filled('status'), function ($query) use ($request) {
                    $query->where('status', $request->status);
                })

                ->get();

            $data = $tasks->map(function ($task) {
                return [
                    'id'             => $task->id,
                    'title'          => $task->title,
                    'description'    => $task->description,
                    'start_date'     => $task->start_date,
                    'end_date'       => $task->end_date,
                    'status'         => $task->status,
                    'category_id'    => $task->category_id,
                    'category_title' => $task->category->title ?? null,
                ];
            });

            return $this->responseSucces($data, 'All tasks fetched successfully');
        } catch (\Exception $e) {
            return $this->responseError($e->getMessage());
        }
    }


    /**
     * Store a newly created task.
     */
    public function store(Request $request)
    {
        $validator = \Validator::make($request->all(), [
            'title'      => 'required|string|max:500',
            'category'   => 'required|integer',
            'start_date' => 'required|date',
            'end_date'   => 'required|date|after_or_equal:start_date',
        ], [
            'title.required'      => 'The title field is required.',
            'category.required'   => 'Please choose a category',
            'category.integer'    => 'The category must be a valid integer.',
            'start_date.required' => 'The start date field is required.',
            'end_date.required'   => 'The end date field is required.',
            'end_date.after_or_equal' => 'The end date must be after or equal to start date.',
        ]);

        if ($validator->fails()) {
            return $this->responseNotFound($validator->errors()->first());
        }

        try {
            $task = Task::create([
                'title'       => $request->title,
                'category_id' => $request->category,
                'description' => $request->description,
                'start_date'  => $request->start_date,
                'end_date'    => $request->end_date,
            ]);

            return $this->responseSucces($task, 'Task created successfully');

        } catch (\Exception $e) {
            return $this->responseError($e->getMessage());
        }
    }

    /**
     * Display the specified task.
     */
    public function show($id)
    {
        $task = Task::find($id);

        if (!$task) {
            return $this->responseNotFound('Task not found');
        }

        return $this->responseSucces($task, 'Task fetched successfully');
    }

    /**
     * Update the specified task.
     */
    public function update(Request $request, $id)
    {
        $task = Task::find($id);

        if (!$task) {
            return $this->responseNotFound('Task not found');
        }

        $validator = \Validator::make($request->all(), [
            'title'      => 'required|string|max:500',
            'category'   => 'required|integer',
            'start_date' => 'required|date',
            'end_date'   => 'required|date|after_or_equal:start_date',
        ], [
            'title.required'      => 'The title field is required.',
            'category.required'   => 'Please choose a category',
            'category.integer'    => 'The category must be a valid integer.',
            'start_date.required' => 'The start date field is required.',
            'end_date.required'   => 'The end date field is required.',
            'end_date.after_or_equal' => 'The end date must be after or equal to start date.',
        ]);

        if ($validator->fails()) {
            return $this->responseNotFound($validator->errors()->first());
        }

        try {
            $task->update([
                'title'       => $request->title,
                'category_id' => $request->category,
                'description' => $request->description,
                'start_date'  => $request->start_date,
                'end_date'    => $request->end_date,
            ]);

            return $this->responseSucces($task, 'Task updated successfully');

        } catch (\Exception $e) {
            return $this->responseError($e->getMessage());
        }
    }

    public function updateStatus(Request $request, $id)
    {
        $task = Task::find($id);
        if (!$task) {
            return $this->responseNotFound('Task not found');
        }

        $validator = \Validator::make($request->all(), [
            'status' => 'required|integer|in:0,1,2',
        ]);

        if ($validator->fails()) {
            return $this->responseError($validator->errors()->first());
        }

        try {
            // Update ONLY the status column
            $task->status = $request->status;
            $task->save();

            return $this->responseSucces($task, 'Status updated successfully');
        } catch (\Exception $e) {
            return $this->responseError($e->getMessage());
        }
    }

    /**
     * Remove the specified task.
     */
    public function destroy($id)
    {
        $task = Task::find($id);

        if (!$task) {
            return $this->responseNotFound('Task not found');
        }

        try {
            $task->delete();
            return $this->responseSucces(null, 'Task deleted successfully');
        } catch (\Exception $e) {
            return $this->responseError($e->getMessage());
        }
    }
}
