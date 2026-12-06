<?php

namespace App\Enums;

enum OrderStatus: string
{
    case Preparing = 'preparing';
    case Sent = 'sent';
    case Received = 'received';
    case Returned='returned';
    case Canceled='canceled';
}
