// Structured data for the town apartment, so search engines link both of its
// names (and the Google Maps listing, "T.M. in Paese") to the same place.
export const townApartmentSchema = {
	'@context': 'https://schema.org',
	'@type': 'LodgingBusiness',
	name: 'Tenuta Montincello in Paese',
	alternateName: ['T.M. in Paese', 'Tenuta Montincello in Town'],
	url: 'https://tenutamontincello.it/appartamento-in-centro-paese/',
	email: 'tenumont@gmail.com',
	telephone: '+39 3475097773',
	address: {
		'@type': 'PostalAddress',
		streetAddress: 'Via Giacomo Leopardi 10',
		addressLocality: 'Vieste',
		postalCode: '71019',
		addressRegion: 'FG',
		addressCountry: 'IT',
	},
	geo: { '@type': 'GeoCoordinates', latitude: 41.8816918, longitude: 16.1713 },
};
