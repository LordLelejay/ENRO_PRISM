<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use App\Models\User;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        $credentials = $request->validate(['username' => ['required', 'string'], 'password' => ['required', 'string']]);
        if ($credentials['username'] !== 'ENRO' || $credentials['password'] !== '00') {
            return response()->json(['message' => 'Invalid credentials.'], 422);
        }

        $user = User::firstOrCreate(
            ['email' => 'enro@local.test'],
            ['name' => 'ENRO', 'password' => Hash::make('00')],
        );

        return response()->json(['user' => $user, 'token' => $user->createToken('flutter-client')->plainTextToken]);
    }

    public function logout(Request $request) { $request->user()->currentAccessToken()->delete(); return response()->noContent(); }
}
