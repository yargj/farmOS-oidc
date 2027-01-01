(function () {
  // Queensland Government public imagery basemaps (no key), added as WMS base
  // layers. The browser requests the tiles, not the farmOS server. Both are
  // ArcGIS ImageServer services under
  // https://spatial-img.information.qld.gov.au/arcgis/services/Basemaps/, and
  // the WMS endpoint is <service>/ImageServer/WMSServer.
  //
  // 1. LatestSatelliteWOS_AllUsers: GetCapabilities (1.3.0) read: layer
  //    LatestSatelliteWOS_AllUsers, EPSG:3857 and image/jpeg listed, 2.4 m
  //    Planet imagery from 2017 Q3, licence CC BY-SA.
  // 2. LatestStateProgram_AllUsers: GetCapabilities (1.3.0) read: layer
  //    LatestStateProgram_AllUsers, EPSG:3857 and image/jpeg listed. Best
  //    openly available State imagery (2022 or older; drone, aircraft and
  //    satellite), Planet 2017 satellite where there is nothing better.
  //    Licence CC BY-NC (non-commercial): the owner judged that the farm's use
  //    is acceptable (see .scratch/farmos/issues/02-qld-satellite-map.md).
  // Attributions are each service's copyrightText (ArcGIS REST description).
  var base = 'https://spatial-img.information.qld.gov.au/arcgis/services/Basemaps/';

  function addQldLayer(instance, title, service, attribution) {
    instance.addLayer('wms', {
      title: title,
      url: base + service + '/ImageServer/WMSServer',
      params: {
        LAYERS: service,
        FORMAT: 'image/jpeg',
      },
      // Base layers (radio buttons in the layer switcher), not visible at
      // first, so OpenStreetMap (added by farmOS-map defaults) stays the
      // default; pick one in the switcher to show it.
      group: 'Base layers',
      base: true,
      visible: false,
      attribution: attribution,
    });
  }

  farmOS.map.behaviors.qld_satellite = {
    attach: function (instance) {
      addQldLayer(
        instance,
        'QLD satellite (2017)',
        'LatestSatelliteWOS_AllUsers',
        'Includes material © Planet Labs Netherlands B.V., reproduced under licence from Planet and Geoplex, all rights reserved 2022.',
      );
      addQldLayer(
        instance,
        'QLD latest aerial imagery',
        'LatestStateProgram_AllUsers',
        'Includes material © State of Queensland (Department of Natural Resources and Mines, Manufacturing and Regional and Rural Development); © Planet Labs Netherlands B.V. reproduced under licence from Planet and Geoplex, all rights reserved, 2026.',
      );
    },
  };
}());
