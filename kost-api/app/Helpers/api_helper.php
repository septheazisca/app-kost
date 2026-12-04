<?php

if (! function_exists('api_ok')) {
    function api_ok($data = null, string $message = 'OK', int $code = 200)
    {
        return service('response')->setStatusCode($code)->setJSON([
            'status'  => 'success',
            'message' => $message,
            'data'    => $data,
        ]);
    }
}

if (! function_exists('api_error')) {
    function api_error(string $message, int $code = 400, $data = null)
    {
        return service('response')->setStatusCode($code)->setJSON([
            'status'  => 'error',
            'message' => $message,
            'data'    => $data,
        ]);
    }
}