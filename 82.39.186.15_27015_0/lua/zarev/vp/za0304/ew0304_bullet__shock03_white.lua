-- oink.industries
-- lua source: lua/zarev/vp/za0304/ew0304_bullet__shock03_white.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		K[5] = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r1 = trunc(r3)
		r3 = toint(r1)
		K[6] = (K[5] >= r3)
		K[7] = (not K[6])
		if K[6] then
			r1 = W[18][2]
		else
			r1 = 0
		end
		if K[6] then
			r2 = (r1 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[7]) then
		else
			r2 = A.RandomAttr[1]
			r1 = A.ScaleAttr[1]
			r4 = mn(0.0, r2)
			r2 = (r4 + (-0.0))
			r4 = clamp(r2, 0.0, 1.0)
			r2 = (r4 + r1)
			r4 = (1.0 / r3)
			r3 = (K[5] * r4)
			K[28] = A.LocalVecAttr[1]
			K[20] = A.LocalVecAttr[2]
			K[26] = A.LocalVecAttr[3]
			r4 = (K[5] + D[2][4])
			r1 = (K[5] < 0.0010000000474974513)
			r5 = ((-0.043943305035189187) * r4)
			r6 = exp2(r5)
			r5 = fma((-32.830826421560914), r6, 32.830826421560914)
			r6 = (0.0 - r5)
			r5 = (r6 + r4)
			r6 = (r5 * 33.33336512250753)
			r5 = (r6 * 0)
			r6 = (r5 * 0)
			r7 = (r5 * (-1))
			r8 = (r5 * 0)
			r5 = ((-0.043943305035189187) * r4)
			r4 = exp2(r5)
			r5 = fma(r4, (-33.33336512250753), 33.33336512250753)
			r4 = fma(r5, K[28], r6)
			r6 = fma(r5, K[20], r7)
			r7 = fma(r5, K[26], r8)
			r8 = (K[5] * (-0.043943305035189187))
			r5 = exp2(r8)
			r8 = fma((-32.830826421560914), r5, 32.830826421560914)
			r5 = (0.0 - r8)
			r8 = (K[5] + r5)
			r5 = (r8 * 33.33336512250753)
			r8 = (r5 * 0)
			r5 = (r8 * 0)
			r9 = (r8 * (-1))
			r10 = (r8 * 0)
			r8 = (K[5] * (-0.043943305035189187))
			r11 = exp2(r8)
			r8 = fma(r11, (-33.33336512250753), 33.33336512250753)
			r11 = fma(r8, K[28], r5)
			r5 = fma(r8, K[20], r9)
			r9 = fma(r8, K[26], r10)
			K[25] = r11
			K[9] = r5
			K[16] = r9
			if r1 then
				r1 = (K[28] * K[28])
				r9 = fma(K[20], K[20], r1)
				r1 = fma(K[26], K[26], r9)
				r9 = rsq(r1)
				r1 = (r9 * K[20])
				r5 = (r9 * K[28])
				r11 = (r9 * K[26])
				r9 = fma(r1, (-0.0010000000474974513), r6)
				r1 = fma(r5, (-0.0010000000474974513), r4)
				r5 = fma(r11, (-0.0010000000474974513), r7)
				K[25] = r1
				K[9] = r9
				K[16] = r5
			end
			r5 = (0.0 - K[25])
			r9 = (r4 + r5)
			r5 = (0.0 - K[9])
			r1 = (r6 + r5)
			r5 = (0.0 - K[16])
			r11 = (r7 + r5)
			r5 = (r9 * D[4][1])
			r8 = (r9 * D[5][1])
			r10 = fma(r1, D[4][2], r5)
			r5 = (r9 * D[6][1])
			r9 = fma(r1, D[5][2], r8)
			r8 = fma(r11, D[4][3], r10)
			r10 = fma(r1, D[6][2], r5)
			r5 = fma(r11, D[5][3], r9)
			r9 = (0.0 + r8)
			r8 = fma(r11, D[6][3], r10)
			r10 = (0.0 + r5)
			r5 = (r9 * r9)
			r11 = (0.0 + r8)
			r8 = fma(r10, r10, r5)
			r5 = fma(r11, r11, r8)
			r8 = sqrt(r5)
			r5 = (r8 < 0.0010000000474974513)
			r8 = (r3 + 0)
			r1 = (r3 >= 0)
			r12 = (r1 and 1.0 or 0.0)
			K[19] = r9
			K[21] = r10
			K[27] = r11
			if r5 then
				r5 = (r4 * D[6][1])
				r11 = (r4 * D[5][1])
				r10 = (r4 * D[4][1])
				r9 = fma(r6, D[6][2], r5)
				r5 = fma(r6, D[5][2], r11)
				r11 = fma(r6, D[4][2], r10)
				r10 = fma(r7, D[6][3], r9)
				r9 = fma(r7, D[5][3], r5)
				r5 = fma(r7, D[4][3], r11)
				r11 = (0.0 + r10)
				r10 = (0.0 + r9)
				r9 = (0.0 + r5)
				K[19] = r9
				K[21] = r10
				K[27] = r11
			end
			r11 = (K[19] * K[19])
			r10 = fma(r12, 0, 0)
			r9 = fma(r12, (-0.41999998688697815), 0.41999998688697815)
			r5 = (r3 >= 0.14000000059604645)
			r1 = (r5 and 1.0 or 0.0)
			r5 = fma(K[21], K[21], r11)
			r11 = fma(r8, 7.8571427811165249, 0.41999998688697815)
			r13 = (r3 >= 0.46000000834465027)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r1)
			r15 = fma(r12, r13, r12)
			r13 = fma(K[27], K[27], r5)
			r5 = (r3 + (-0.14000000059604645))
			r12 = rsq(r13)
			r13 = fma(r11, r15, r9)
			r11 = A.ScaleAttr[2]
			r9 = (0.0 - r14)
			r16 = fma(r1, r9, r1)
			r1 = fma(0.90624985884642573, r5, 1.5199999809265137)
			r9 = (r3 + (-0.46000000834465027))
			r17 = fma(r8, 6.4285712309029641, 0)
			r8 = (r3 >= 1)
			r3 = (r8 and 1.0 or 0.0)
			K[17] = (r12 * K[21])
			r8 = fma(r1, r16, r13)
			r13 = fma(0.3518519632528529, r9, 1.809999942779541)
			K[30] = (r12 * K[27])
			r1 = fma(2.0624998457497021, r5, 0.89999997615814209)
			r5 = (0.0 - r3)
			r18 = fma(r14, r5, r14)
			r14 = (0.0 - W[16][3])
			r5 = (K[17] * r14)
			r14 = fma(r17, r15, r10)
			K[23] = (r12 * K[19])
			r12 = (0.0 - W[16][1])
			r15 = (K[30] * r12)
			r12 = fma(0.81481493337000865, r9, 1.559999942779541)
			r9 = fma(r13, r18, r8)
			r8 = (0.0 - W[16][2])
			r13 = (0.0 - r5)
			r5 = fma(K[30], r8, r13)
			r8 = fma(r1, r16, r14)
			r1 = (0.0 - W[16][2])
			r14 = (K[23] * r1)
			r1 = (0.0 - W[16][3])
			r16 = (0.0 - r15)
			r15 = fma(K[23], r1, r16)
			r16 = fma(r3, 2, r9)
			r9 = (r5 * r5)
			r1 = fma(r12, r18, r8)
			r8 = (r16 * r11)
			r11 = (0.0 - W[16][1])
			r16 = (0.0 - r14)
			r14 = fma(K[17], r11, r16)
			r11 = fma(r15, r15, r9)
			r9 = fma(r3, 2, r1)
			K[15] = (r8 * D[3][3])
			r8 = fma(r14, r14, r11)
			r11 = (r2 * r9)
			r9 = A.ScaleAttr[4]
			K[33] = rsq(r8)
			K[22] = (r11 * D[3][2])
			r11 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			K[32] = (r5 * K[33])
			K[31] = (r15 * K[33])
			K[11] = (r14 * K[33])
			r14 = fma(r4, r9, r11)
			K[29] = fma(r6, r9, r8)
			K[18] = fma(r7, r9, r2)
			r2 = (r14 * D[6][1])
			r9 = (r14 * D[4][1])
			r7 = (r14 * D[5][1])
			r14 = fma(K[29], D[6][2], r2)
			r2 = fma(K[29], D[4][2], r9)
			r9 = fma(K[29], D[5][2], r7)
			r7 = fma(K[18], D[4][3], r2)
			r2 = fma(K[18], D[5][3], r9)
			r9 = fma(K[18], D[6][3], r14)
			K[24] = (r7 + D[4][4])
			K[8] = (r2 + D[5][4])
			K[34] = (r9 + D[6][4])
			r9 = (0.0 - W[17][1])
			r2 = (K[24] + r9)
			r9 = (0.0 - W[17][2])
			r7 = (K[8] + r9)
			K[14] = (0.0 - K[24])
			K[10] = (0.0 - K[8])
			r9 = (r2 * r2)
			r2 = (0.0 - W[17][3])
			r14 = (K[34] + r2)
			r2 = fma(r7, r7, r9)
			r7 = fma(r14, r14, r2)
			r14 = sqrt(r7)
			r7 = mn(r14, 4)
			K[13] = (r7 * 0.25)
			K[12] = (0.0 - K[34])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r8 = (r6 ~= 0)
			r6 = r5
			if r7 then
				r6 = 0.5
			end
			r5 = r6
			if r8 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r5 = (-0.5)
			end
			if (not r8) then
				r9 = (-0.5)
			end
			r8 = fma(0.5, 0.80000001192092896, r9)
			r9 = (K[15] * r8)
			r8 = fma(0.5, 0, r5)
			r5 = (K[23] * r9)
			r7 = (K[17] * r9)
			r6 = (K[30] * r9)
			r9 = (K[22] * r8)
			r8 = fma(r9, K[32], r5)
			r5 = fma(r9, K[31], r7)
			r7 = fma(r9, K[11], r6)
			r9 = (0.0 + r8)
			r8 = (0.0 + r5)
			r5 = (0.0 + r7)
			r6 = (r9 * r9)
			r10 = fma(r8, r8, r6)
			r6 = fma(r5, r5, r10)
			r10 = sqrt(r6)
			r11 = (r10 > 0.0)
			r10 = (r9 + K[24])
			r12 = (r8 + K[8])
			r13 = (r5 + K[34])
			r14 = K[33]
			r15 = r7
			r7 = K[29]
			r16 = K[18]
			r17 = K[19]
			r18 = K[21]
			r19 = K[27]
			r20 = r10
			r21 = r12
			r22 = r13
			if r11 then
				r11 = (0.0 < D[2][4])
				if r11 then
					r14 = D[2][4]
				end
				if r11 then
					r23 = (1.0 / r14)
					r15 = r23
				end
				r23 = r15
				if r11 then
					r14 = (r15 * K[19])
					r7 = r14
				end
				r14 = r7
				if r11 then
					r7 = (r15 * K[21])
					r16 = r7
				end
				r7 = r16
				if r11 then
					r16 = (r15 * K[27])
					r23 = r16
				end
				r16 = r23
				if (not r11) then
					r11 = (K[5] + 1.0)
					r23 = ((-0.043943305035189187) * r11)
					r15 = exp2(r23)
					r23 = fma((-32.830826421560914), r15, 32.830826421560914)
					r15 = (0.0 - r23)
					r23 = (r11 + r15)
					r15 = (r23 * 33.33336512250753)
					r23 = (r15 * 0)
					r15 = (r23 * 0)
					r24 = (r23 * (-1))
					r25 = (r23 * 0)
					r23 = ((-0.043943305035189187) * r11)
					r11 = exp2(r23)
					r23 = fma(r11, (-33.33336512250753), 33.33336512250753)
					r11 = fma(r23, K[28], r15)
					r15 = fma(r23, K[20], r24)
					r24 = fma(r23, K[26], r25)
					r25 = (0.0 - K[25])
					r23 = (r11 + r25)
					r11 = (0.0 - K[9])
					r25 = (r15 + r11)
					r11 = (0.0 - K[16])
					r15 = (r24 + r11)
					r11 = (r23 * D[4][1])
					r24 = (r23 * D[5][1])
					r26 = (r23 * D[6][1])
					r23 = fma(r25, D[4][2], r11)
					r11 = fma(r25, D[5][2], r24)
					r24 = fma(r25, D[6][2], r26)
					r25 = fma(r15, D[4][3], r23)
					r23 = fma(r15, D[5][3], r11)
					r11 = fma(r15, D[6][3], r24)
					r24 = (0.0 + r25)
					r25 = (0.0 + r23)
					r23 = (0.0 + r11)
					r17 = r24
					r18 = r25
					r19 = r23
					r14 = r24
					r7 = r25
					r16 = r23
				end
				r23 = (r17 * r17)
				r25 = rsq(r6)
				r6 = fma(r18, r18, r23)
				r23 = fma(r19, r19, r6)
				r6 = (r9 * r25)
				r9 = sqrt(r23)
				r24 = (r8 * r25)
				r8 = (r5 * r25)
				r25 = (r9 > 0.0)
				if r25 then
					r25 = rsq(r23)
					r23 = (r25 * r17)
					r17 = (r25 * r18)
					r18 = (r6 * r23)
					r23 = (r25 * r19)
					r25 = fma(r24, r17, r18)
					r24 = (r14 * 0.60000002384185791)
					r14 = (r7 * 0.60000002384185791)
					r7 = fma(r8, r23, r25)
					r25 = (r16 * 0.60000002384185791)
					r16 = fma(r7, r24, r10)
					r24 = fma(r7, r14, r12)
					r12 = fma(r7, r25, r13)
					r20 = r16
					r21 = r24
					r22 = r12
				end
			end
			r12 = (K[14] + r20)
			r20 = (K[10] + r21)
			r21 = (K[12] + r22)
			r22 = fma(K[13], r12, K[24])
			r12 = fma(K[13], r20, K[8])
			r20 = fma(K[13], r21, K[34])
			r21 = (r22 * W[0][1])
			r24 = (r22 * W[1][1])
			r16 = (r22 * W[2][1])
			r13 = (r22 * W[9][1])
			r7 = (r22 * W[8][1])
			r25 = fma(r12, W[0][2], r21)
			r21 = fma(r12, W[1][2], r24)
			r24 = fma(r12, W[2][2], r16)
			r16 = (r22 * W[3][1])
			r14 = fma(r12, W[9][2], r13)
			r13 = fma(r12, W[8][2], r7)
			r7 = fma(r20, W[0][3], r25)
			r25 = fma(r20, W[1][3], r21)
			r21 = fma(r20, W[2][3], r24)
			r24 = fma(r12, W[3][2], r16)
			r16 = fma(r20, W[9][3], r14)
			r14 = fma(r20, W[8][3], r13)
			r13 = (r7 + W[0][4])
			r7 = (r25 + W[1][4])
			r25 = (r21 + W[2][4])
			r21 = fma(r20, W[3][3], r24)
			r24 = (r13 * W[7][1])
			r10 = (r13 * W[6][1])
			r13 = (r25 + 0)
			r25 = (r21 + W[3][4])
			r21 = fma(r7, W[7][2], r24)
			r24 = fma(r7, W[6][2], r10)
			r7 = (r22 * W[11][1])
			r22 = fma(r13, W[7][3], r21)
			r21 = fma(r13, W[6][3], r24)
			r24 = fma(r12, W[11][2], r7)
			r12 = fma(r25, W[7][4], r22)
			r22 = fma(r25, W[6][4], r21)
			r21 = (1.0 / r12)
			r12 = fma(r20, W[11][3], r24)
			r24 = (r16 + W[9][4])
			r16 = (r14 + W[8][4])
			r14 = (r12 + W[11][4])
			r12 = (r22 * r21)
			r21 = (r14 * r12)
			r3 = r16
			r2 = r24
			r1 = r21
			r4 = r14
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

