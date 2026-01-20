<?php
    if (!function_exists('app_lang')) {
        function app_lang($en, $km)
        {
            $lang = request()->language;
            return $lang == 'en' ? $en ?? '' : $km ?? '';
        }
    }