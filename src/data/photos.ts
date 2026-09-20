// Photo sets, one folder per set: the four holiday homes plus the estate
// exteriors used by the gallery page.
//
// The files are named after the camera timestamp, so sorting by filename keeps
// them in the order they were shot — which groups each room or location
// together. Globbing the folders instead of importing file by file means
// dropping a photo in or out of a folder is enough; the IT and EN pages can't
// drift apart.

const folders = {
	// Bilocale 2-4 persone
	bilo2: import.meta.glob<{ default: ImageMetadata }>('../assets/images/bilo2/*.{jpg,jpeg,png}', {
		eager: true,
	}),
	// Bilocale 5 persone
	bilo5: import.meta.glob<{ default: ImageMetadata }>('../assets/images/bilo5/*.{jpg,jpeg,png}', {
		eager: true,
	}),
	// Trilocale 4 persone
	trilo4: import.meta.glob<{ default: ImageMetadata }>('../assets/images/trilo4/*.{jpg,jpeg,png}', {
		eager: true,
	}),
	// Trilocale 5 persone
	trilo5: import.meta.glob<{ default: ImageMetadata }>('../assets/images/trilo5/*.{jpg,jpeg,png}', {
		eager: true,
	}),
	// Grounds, olive grove and outdoor areas — the gallery page
	esterni: import.meta.glob<{ default: ImageMetadata }>(
		'../assets/images/esterni/*.{jpg,jpeg,png}',
		{ eager: true },
	),
};

function sorted(modules: Record<string, { default: ImageMetadata }>): ImageMetadata[] {
	return Object.keys(modules)
		.sort((a, b) => a.localeCompare(b, 'en', { numeric: true }))
		.map((path) => modules[path].default);
}

export const bilocale24Photos = sorted(folders.bilo2);
export const bilocale5Photos = sorted(folders.bilo5);
export const trilocale4Photos = sorted(folders.trilo4);
export const trilocale5Photos = sorted(folders.trilo5);
export const esterniPhotos = sorted(folders.esterni);

for (const [name, photos] of Object.entries({
	bilo2: bilocale24Photos,
	bilo5: bilocale5Photos,
	trilo4: trilocale4Photos,
	trilo5: trilocale5Photos,
	esterni: esterniPhotos,
})) {
	if (photos.length === 0) {
		throw new Error(`No photos found in src/assets/images/${name}/`);
	}
}

/** Numbered alt text for a whole set, e.g. "La Tenuta Montincello, foto 7". */
export function numberedAlts(photos: ImageMetadata[], prefix: string, noun: string) {
	return photos.map((src, i) => ({ src, alt: `${prefix}, ${noun} ${i + 1}` }));
}
