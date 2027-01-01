(function () {
  // Queensland Government "Whole-of-state satellite basemap (all users)", a
  // public WMS (no key). GetCapabilities (1.3.0): layer
  // LatestSatelliteWOS_AllUsers, CRS EPSG:3857 listed, image/jpeg listed,
  // 2.4 m Planet imagery from 2017 Q3, licence CC BY-SA. The browser requests
  // the tiles, not the farmOS server.
  farmOS.map.behaviors.qld_satellite = {
    attach: function (instance) {
      instance.addLayer('wms', {
        title: 'QLD satellite (2017)',
        url: 'https://spatial-img.information.qld.gov.au/arcgis/services/Basemaps/LatestSatelliteWOS_AllUsers/ImageServer/WMSServer',
        params: {
          LAYERS: 'LatestSatelliteWOS_AllUsers',
          FORMAT: 'image/jpeg',
        },
        group: 'Base layers',
        base: true,
        visible: true,
        // TODO: replace with the exact "Credits (Attribution)" text from the
        // service's QSpatial metadata record (the licence requires it). This
        // wording is a placeholder.
        attribution: 'Imagery © State of Queensland (Department of Resources) 2017, Planet Labs Inc. CC BY-SA',
      });
    },
  };
}());
