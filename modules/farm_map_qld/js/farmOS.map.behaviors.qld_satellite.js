(function () {
  // Queensland Government whole-of-state satellite basemap (no key), added as a
  // WMS base layer. The browser requests the tiles, not the farmOS server.
  // Service: LatestSatelliteWOS_AllUsers (ArcGIS ImageServer). GetCapabilities
  // (1.3.0) read: layer LatestSatelliteWOS_AllUsers, EPSG:3857 and image/jpeg
  // listed, 2.4 m Planet imagery from 2017 Q3, licence CC BY-SA.
  //
  // The service LatestStateProgram_AllUsers (better aerial imagery) is not used
  // on purpose: its licence is CC BY-NC (non-commercial) and the farm is a
  // business.
  //
  // The attribution is the service's copyrightText (ArcGIS REST description).
  farmOS.map.behaviors.qld_satellite = {
    attach: function (instance) {
      instance.addLayer('wms', {
        title: 'QLD satellite (2017)',
        url: 'https://spatial-img.information.qld.gov.au/arcgis/services/Basemaps/LatestSatelliteWOS_AllUsers/ImageServer/WMSServer',
        params: {
          LAYERS: 'LatestSatelliteWOS_AllUsers',
          FORMAT: 'image/jpeg',
        },
        // A base layer (radio button in the layer switcher), not visible at
        // first, so OpenStreetMap (added by farmOS-map defaults) stays the
        // default; pick this layer in the switcher to show it.
        group: 'Base layers',
        base: true,
        visible: false,
        attribution: 'Includes material © Planet Labs Netherlands B.V., reproduced under licence from Planet and Geoplex, all rights reserved 2022.',
      });
    },
  };
}());
