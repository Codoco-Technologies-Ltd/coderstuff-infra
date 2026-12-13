<?php

declare(strict_types=1);

function label(string $name): string
{
    return trim($name) === '' ? 'unnamed' : trim($name);
}
