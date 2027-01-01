<?php

declare(strict_types=1);

namespace Drupal\farm_map_qld\EventSubscriber;

use Drupal\farm_map\Event\MapRenderEvent;
use Symfony\Component\EventDispatcher\EventSubscriberInterface;

/**
 * Adds the qld_satellite behavior to every farmOS map.
 *
 * Modelled on farm_map_google's MapRenderEventSubscriber (farmOS
 * modules/core/map/modules/google/), without the API key: the service is
 * public.
 */
class MapRenderEventSubscriber implements EventSubscriberInterface {

  /**
   * {@inheritdoc}
   */
  public static function getSubscribedEvents(): array {
    return [
      MapRenderEvent::EVENT_NAME => 'onMapRender',
    ];
  }

  /**
   * React to the MapRenderEvent.
   *
   * @param \Drupal\farm_map\Event\MapRenderEvent $event
   *   The MapRenderEvent.
   */
  public function onMapRender(MapRenderEvent $event) {
    $event->addBehavior('qld_satellite');
  }

}
