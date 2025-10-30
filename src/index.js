import lerp from 'lerp';
import Globe from 'globe.gl';
import * as topojson from 'topojson-client';
import { MeshBasicMaterial } from 'three';
import p from './p.json';
import './index.css';

const globeColor = '#a3b18a';
const polygonColor = '#3a5a40';

const polygonMaterial = (
  new MeshBasicMaterial({
    color: polygonColor,
    polygonOffset: true,
    polygonOffsetUnits: -10,
    polygonOffsetFactor: -10,
  })
);

const globeMaterial = (
  new MeshBasicMaterial({
    color: globeColor,
  })
);

const polygonsData = (
  topojson.feature(
    p, p.objects.land
  ).features
);

const globeElement = (
  document.querySelector(
    '#globe'
  )
);

function getAltitude() {
  const width = window.innerWidth;
  const clamp = (value, min, max) => Math.max(min, Math.min(max, value));
  const t = clamp((width - 375) / (1024 - 375), 0, 1);
  return lerp(6, 3, t);
}

const globe = new Globe(globeElement);
globe.backgroundColor('rgba(0,0,0,0)');
globe.pointOfView({ lng: 275, lat: 10 });
globe.polygonCapMaterial(polygonMaterial);
globe.globeMaterial(globeMaterial);
globe.polygonsData(polygonsData);
globe.showAtmosphere(false);
globe.polygonAltitude(0);

globe.pointOfView({ 
  altitude: getAltitude()
});

globe.controls().autoRotate = true;
globe.controls().autoRotateSpeed = -2;
globe.controls().enableZoom = false;
globe.controls().enablePan = false;
