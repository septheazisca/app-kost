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

// if (! function_exists('api_proof_file')) {
//     function api_proof_file(?string $filename)
//     {
//         $filename = basename((string) $filename);
//         $path     = WRITEPATH . 'uploads/proofs/' . $filename;

//         if ($filename === '' || ! is_file($path)) {
//             return api_error('File bukti tidak ditemukan', 404);
//         }

//         return service('response')
//             ->setStatusCode(200)
//             ->setHeader('Content-Type', str_ends_with($filename, '.png') ? 'image/png' : 'image/jpeg')
//             ->setHeader('Cache-Control', 'private, max-age=3600')
//             ->setBody(file_get_contents($path));
//     }
// }

if (! function_exists('api_image_file')) {
    function api_image_file(string $subdir, ?string $filename)
    {
        $filename = basename((string) $filename);
        $path     = WRITEPATH . 'uploads/' . $subdir . '/' . $filename;

        if ($filename === '' || ! is_file($path)) {
            return api_error('File tidak ditemukan', 404);
        }

        return service('response')
            ->setStatusCode(200)
            ->setHeader('Content-Type', str_ends_with($filename, '.png') ? 'image/png' : 'image/jpeg')
            ->setHeader('Cache-Control', 'private, max-age=3600')
            ->setBody(file_get_contents($path));
    }
}

if (! function_exists('api_proof_file')) {
    function api_proof_file(?string $filename)
    {
        return api_image_file('proofs', $filename);
    }
}