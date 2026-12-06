<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([
            UserSeeder::class,
            CategorySeeder::class,
            BrandSeeder::class,
            SizeSeeder::class,
            ColorSeeder::class,
            ProductSeeder::class,
            ProductVariantSeeder::class,

            CartSeeder::class,
            WishlistSeeder::class,
            OrderSeeder::class,
            PaymentSeeder::class,
            CartItemSeeder::class,
            OrderItemSeeder::class,
        ]);
    }
}
