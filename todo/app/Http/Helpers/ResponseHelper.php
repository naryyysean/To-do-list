<?php

namespace App\Helpers; // this is the location of the file

class ResponseHelper
{
    
    
    public static function Success($data = null, $message=null,  $metadata = [])
    {
        $response = [
            'code' => 200,
            'status' => 'OK',
            'message' => $message ?? 'Successfully',
            'data' => $data,
        ];

        // Include metadata only if it is not empty
        if (!empty($metadata)) {
            $response['metadata'] = $metadata;
        }

        return response()->json($response);
    }

    public static function NotFound($message= null)
    {
        $response = [
            'code' => 404,
            'status' => 'error',
            'message' => $message ?? 'Not Found',
        ];
        return response()->json($response);
    }
    
    public static function sever_error($details=null,$message = null)
    {
        $response = [
            'code' => 500,
            'status' => 'error',
            'message' => $message ?? 'Internal Server Error',
            'details' => $details,
        ];
        return response()->json($response);
    }

    
    public static function Unauthorized($message)
    {
        $response = [
            'code' => 401,
            'status' => 'error',
            'message' => $message ?? 'Unauthorized',
        ];
        return response()->json($response);
    }

    public static function validation($message = null)
    {
        $response = [
            'code' => 400,
            'status' => 'error',
            'message' => $message ?? 'Required fields',
        ];
        return response()->json($response);
    }
}