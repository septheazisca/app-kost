<?php

namespace App\Libraries;

use CodeIgniter\HTTP\Files\UploadedFile;

class ImageUpload
{
    private const MAX_BYTES = 2097152; // 2 MB
    private const ALLOWED   = ['image/jpeg' => 'jpg', 'image/png' => 'png'];

    /** @return array{0: ?string, 1: ?string} [pesan error, nama file tersimpan] */
    public static function store(?UploadedFile $file, string $subdir, string $label = 'Foto'): array
    {
        if (! $file || $file->getError() === UPLOAD_ERR_NO_FILE) {
            return ["$label wajib diunggah", null];
        }
        if (in_array($file->getError(), [UPLOAD_ERR_INI_SIZE, UPLOAD_ERR_FORM_SIZE], true)) {
            return ['Ukuran file maksimal 2 MB', null];
        }
        if (! $file->isValid()) {
            return ['Upload gagal, coba lagi', null];
        }
        if ($file->getSize() > self::MAX_BYTES) {
            return ['Ukuran file maksimal 2 MB', null];
        }

        // Dicek dari isi file, bukan dari nama atau klaim klien
        $mime = $file->getMimeType();
        if (! isset(self::ALLOWED[$mime])) {
            return ['File harus berformat JPG atau PNG', null];
        }
        if (@getimagesize($file->getTempName()) === false) {
            return ['File bukan gambar yang valid', null];
        }

        $dir = WRITEPATH . 'uploads/' . $subdir;
        if (! is_dir($dir) && ! mkdir($dir, 0775, true)) {
            return ['Gagal menyiapkan folder upload', null];
        }

        $name = bin2hex(random_bytes(16)) . '.' . self::ALLOWED[$mime]; // nama diacak
        $file->move($dir, $name);

        return [null, $name];
    }
}