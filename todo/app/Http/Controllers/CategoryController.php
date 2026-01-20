<?php

namespace App\Http\Controllers;

use App\Models\Category;
use Illuminate\Http\Request;
use App\Http\Controllers\BaseController;

class CategoryController extends BaseController
{
    public function store(Request $request)
    {
        $validator = \Validator::make($request->all(), [
            'title' => 'required|string|max:255|unique:categories,title',
        ], [
            'title.required' => 'The title field is required.',
            'title.unique'   => 'The title has already been taken.',
        ]);
        if ($validator->fails()) {
            return $this->responseNotFound($validator->errors()->first());
        }
        try {
            $category = Category::create([
                'title'       => $request->title,
                'color'        => $request->color,
                'description' => $request->description,
            ]);
            return $this->responseSucces($category, 'Category created successfully');

        } catch (\Exception $e) {
            return $this->responseError($e->getMessage());
        }
    }

    public function index()
    {
        try {
            $categories = Category::select(
                'id',
                'title',
                'color',
                'description'
            )->get();
            return $this->responseSucces($categories, 'Success');
        } catch (\Exception $e) {
            return $this->responseError($e->getMessage());
        }
    }
     public function update(Request $request, $id)
    {
        $category = Category::find($id);

        if (!$category) {
            return $this->responseNotFound('Category not found');
        }

        $validator = \Validator::make($request->all(), [
            'title' => 'required|string|max:255|unique:categories,title,' . $id,
        ], [
            'title.required' => 'The title field is required.',
            'title.unique'   => 'The title has already been taken.',
        ]);

        if ($validator->fails()) {
            return $this->responseNotFound($validator->errors()->first());
        }

        try {
            $category->update([
                'title'       => $request->title,
                'color'       => $request->color,
                'description' => $request->description,
            ]);

            return $this->responseSucces($category, 'Category updated successfully');
        } catch (\Exception $e) {
            return $this->responseError($e->getMessage());
        }
    }

    // -------------------- DELETE --------------------
    public function destroy($id)
    {
        $category = Category::find($id);

        if (!$category) {
            return $this->responseNotFound('Category not found');
        }

        try {
            $category->delete();
            return $this->responseSucces(null, 'Category deleted successfully');
        } catch (\Exception $e) {
            return $this->responseError($e->getMessage());
        }
    }
}
