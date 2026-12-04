<?php

use CodeIgniter\Router\RouteCollection;

/** @var RouteCollection $routes */
$routes->get('/', 'Home::index');

$routes->options('(:any)', static function () {});

$routes->group('api', ['namespace' => 'App\Controllers\Api'], static function ($routes) {
    $routes->post('auth/login', 'AuthController::login');

    $routes->group('', ['filter' => 'auth'], static function ($routes) {
        $routes->get('auth/me', 'AuthController::me');
        $routes->post('auth/change-password', 'AuthController::changePassword');
    });

    $routes->group('owner', ['filter' => ['auth', 'owner']], static function ($routes) {
        $routes->get('ping', 'PingController::owner');
        $routes->get('facilities', 'Owner\FacilityController::index');
        $routes->post('facilities', 'Owner\FacilityController::create');
        $routes->put('facilities/(:num)', 'Owner\FacilityController::update/$1');
        $routes->delete('facilities/(:num)', 'Owner\FacilityController::delete/$1');
        $routes->get('rooms/vacant', 'Owner\RoomController::vacant');
        $routes->get('rooms', 'Owner\RoomController::index');
        $routes->get('rooms/(:num)', 'Owner\RoomController::show/$1');
        $routes->post('rooms', 'Owner\RoomController::create');
        $routes->put('rooms/(:num)', 'Owner\RoomController::update/$1');
        $routes->delete('rooms/(:num)', 'Owner\RoomController::delete/$1');
    });

    $routes->group('tenant', ['filter' => ['auth', 'tenant']], static function ($routes) {
        $routes->get('ping', 'PingController::tenant');
    });
});