<?php

declare(strict_types=1);

require __DIR__.'/../src/label.php';

if (label('  ') !== 'unnamed' || label(' hr ') !== 'hr') {
    fwrite(STDERR, "label() failed\n");
    exit(1);
}
