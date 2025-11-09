<?php

declare(strict_types=1);

namespace LocalTurismo\Domain\User\ValueObject;

use Ramsey\Uuid\Uuid;
use Ramsey\Uuid\UuidInterface;


/**
 * Location Value Object
 * 
 * Represents geographic coordinates with distance calculation
 */
final class Location
{
    private float $latitude;
    private float $longitude;

    private function __construct(float $latitude, float $longitude)
    {
        $this->latitude = $latitude;
        $this->longitude = $longitude;
    }

    public static function fromCoordinates(float $latitude, float $longitude): self
    {
        self::validateLatitude($latitude);
        self::validateLongitude($longitude);

        return new self($latitude, $longitude);
    }

    public function latitude(): float
    {
        return $this->latitude;
    }

    public function longitude(): float
    {
        return $this->longitude;
    }

    /**
     * Calculate distance to another location using Haversine formula
     * 
     * @return float Distance in kilometers
     */
    public function distanceTo(Location $other): float
    {
        $earthRadius = 6371; // Earth's radius in kilometers

        $latFrom = deg2rad($this->latitude);
        $lonFrom = deg2rad($this->longitude);
        $latTo = deg2rad($other->latitude);
        $lonTo = deg2rad($other->longitude);

        $latDelta = $latTo - $latFrom;
        $lonDelta = $lonTo - $lonFrom;

        $angle = 2 * asin(sqrt(
            pow(sin($latDelta / 2), 2) +
                cos($latFrom) * cos($latTo) * pow(sin($lonDelta / 2), 2)
        ));

        return $angle * $earthRadius;
    }

    /**
     * Check if location is within radius (in kilometers)
     */
    public function isWithinRadius(Location $center, float $radiusKm): bool
    {
        return $this->distanceTo($center) <= $radiusKm;
    }

    public function equals(Location $other): bool
    {
        return abs($this->latitude - $other->latitude) < 0.0001
            && abs($this->longitude - $other->longitude) < 0.0001;
    }

    private static function validateLatitude(float $latitude): void
    {
        if ($latitude < -90 || $latitude > 90) {
            throw new \InvalidArgumentException(
                "Latitude must be between -90 and 90, got: {$latitude}"
            );
        }
    }

    private static function validateLongitude(float $longitude): void
    {
        if ($longitude < -180 || $longitude > 180) {
            throw new \InvalidArgumentException(
                "Longitude must be between -180 and 180, got: {$longitude}"
            );
        }
    }

    public function toArray(): array
    {
        return [
            'latitude' => $this->latitude,
            'longitude' => $this->longitude,
        ];
    }
}
