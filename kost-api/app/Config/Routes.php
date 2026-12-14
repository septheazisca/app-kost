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
        $routes->get('tenants', 'Owner\TenantController::index');
        $routes->get('tenants/(:num)', 'Owner\TenantController::show/$1');
        $routes->post('tenants', 'Owner\TenantController::create');
        $routes->put('tenants/(:num)', 'Owner\TenantController::update/$1');
        $routes->delete('tenants/(:num)', 'Owner\TenantController::delete/$1');
        $routes->post('tenants/(:num)/reset-password', 'Owner\TenantController::resetPassword/$1');
        $routes->post('tenants/(:num)/checkout', 'Owner\TenantController::checkout/$1');
        $routes->get('settings', 'Owner\SettingController::show');
        $routes->put('settings', 'Owner\SettingController::update');
        $routes->get('invoices', 'Owner\InvoiceController::index');
        $routes->post('invoices/generate', 'Owner\InvoiceController::generate');
        $routes->get('invoices/(:num)', 'Owner\InvoiceController::show/$1');
        $routes->get('payments/(:num)/proof', 'Owner\PaymentController::proof/$1');
        $routes->get('payments', 'Owner\PaymentController::index');
        $routes->get('payments/(:num)', 'Owner\PaymentController::show/$1');
        $routes->post('payments/(:num)/approve', 'Owner\PaymentController::approve/$1');
        $routes->post('payments/(:num)/reject', 'Owner\PaymentController::reject/$1');
        $routes->get('expenses', 'Owner\ExpenseController::index');
        $routes->post('expenses', 'Owner\ExpenseController::create');
        $routes->put('expenses/(:num)', 'Owner\ExpenseController::update/$1');
        $routes->delete('expenses/(:num)', 'Owner\ExpenseController::delete/$1');
        $routes->get('damage-reports', 'Owner\DamageReportController::index');
        $routes->get('damage-reports/(:num)', 'Owner\DamageReportController::show/$1');
        $routes->get('damage-reports/(:num)/photo', 'Owner\DamageReportController::photo/$1');
        $routes->put('damage-reports/(:num)/status', 'Owner\DamageReportController::updateStatus/$1');
        $routes->post('damage-reports/(:num)/to-expense', 'Owner\DamageReportController::toExpense/$1');
        $routes->get('dashboard/summary', 'Owner\DashboardController::summary');
        $routes->get('dashboard/finance', 'Owner\DashboardController::finance');
        $routes->get('dashboard/occupancy', 'Owner\DashboardController::occupancy');
        $routes->get('dashboard/punctuality', 'Owner\DashboardController::punctuality');
        $routes->get('ratings', 'Owner\RatingController::index');
    });

    $routes->group('tenant', ['filter' => ['auth', 'tenant']], static function ($routes) {
        $routes->get('ping', 'PingController::tenant');
        $routes->get('profile', 'Tenant\ProfileController::show');
        $routes->get('rooms/vacant', 'Tenant\RoomController::vacant');
        $routes->get('invoices', 'Tenant\InvoiceController::index');
        $routes->get('invoices/(:num)', 'Tenant\InvoiceController::show/$1');
        $routes->get('settings/bank', 'Tenant\SettingController::bank');
        $routes->post('invoices/(:num)/payments', 'Tenant\PaymentController::upload/$1');
        $routes->get('payments/(:num)/proof', 'Tenant\PaymentController::proof/$1');
        $routes->get('damage-reports', 'Tenant\DamageReportController::index');
        $routes->post('damage-reports', 'Tenant\DamageReportController::create');
        $routes->get('damage-reports/(:num)/photo', 'Tenant\DamageReportController::photo/$1');
        $routes->get('payments', 'Tenant\PaymentController::index');
        $routes->get('ratings', 'Tenant\RatingController::index');
        $routes->post('ratings', 'Tenant\RatingController::create');
    });
});
