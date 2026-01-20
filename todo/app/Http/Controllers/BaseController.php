<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;


class BaseController extends Controller
{
    public function responseSucces($result, $message)
    {
        return response()->json([
            'status' => 'OK',
            'status_code' => Response::HTTP_OK,
            'message' => $message ?? "Success",
            'data' => $result
        ]);
    }

    public function responseError($error, $message = null)
    {
        return response()->json([
            'status' => 'error',
            'status_code' => Response::HTTP_INTERNAL_SERVER_ERROR,
            'message' => $message ?? "Http Internal Server Error",
            'error' => $error
        ]);
    }

    public function responseNotFound($message = null)
    {
        return response()->json([
            'status' => 'error',
            'status_code' => Response::HTTP_NOT_FOUND,
            'message' => $message ?? "Resource not found"
        ]);
    }

    public function responseUnauthorized($message = null)
    {
        return response()->json([
            'status' => 'error',
            'status_code' => Response::HTTP_UNAUTHORIZED,
            'message' => $message ?? "Unauthorized"
        ]);
    }
}
