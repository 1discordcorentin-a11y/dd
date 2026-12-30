-- oink.industries
-- lua source: lua/zarev/vp/za0420/ew0420_impact__shock02.lua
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
			K[16] = A.LocalVecAttr[3]
			r4 = (K[5] + D[2][4])
			r1 = (K[5] < 0.0010000000474974513)
			r5 = ((-0.11247471066569367) * r4)
			r6 = exp2(r5)
			r5 = fma((-12.826839130869992), r6, 12.826839130869992)
			r6 = (0.0 - r5)
			r5 = (r6 + r4)
			r6 = (r5 * 13.333335452609928)
			r5 = (r6 * 0)
			r6 = (r5 * 0)
			r7 = (r5 * (-1))
			r8 = (r5 * 0)
			r5 = ((-0.11247471066569367) * r4)
			r4 = exp2(r5)
			r5 = fma(r4, (-13.333335452609928), 13.333335452609928)
			r4 = fma(r5, K[28], r6)
			r6 = fma(r5, K[20], r7)
			r7 = fma(r5, K[16], r8)
			r8 = (K[5] * (-0.11247471066569367))
			r5 = exp2(r8)
			r8 = fma((-12.826839130869992), r5, 12.826839130869992)
			r5 = (0.0 - r8)
			r8 = (K[5] + r5)
			r5 = (r8 * 13.333335452609928)
			r8 = (r5 * 0)
			r5 = (r8 * 0)
			r9 = (r8 * (-1))
			r10 = (r8 * 0)
			r8 = (K[5] * (-0.11247471066569367))
			r11 = exp2(r8)
			r8 = fma(r11, (-13.333335452609928), 13.333335452609928)
			r11 = fma(r8, K[28], r5)
			r5 = fma(r8, K[20], r9)
			r9 = fma(r8, K[16], r10)
			K[10] = r11
			K[8] = r5
			K[9] = r9
			if r1 then
				r1 = (K[28] * K[28])
				r9 = fma(K[20], K[20], r1)
				r1 = fma(K[16], K[16], r9)
				r9 = rsq(r1)
				r1 = (r9 * K[20])
				r5 = (r9 * K[28])
				r11 = (r9 * K[16])
				r9 = fma(r1, (-0.0010000000474974513), r6)
				r1 = fma(r5, (-0.0010000000474974513), r4)
				r5 = fma(r11, (-0.0010000000474974513), r7)
				K[10] = r1
				K[8] = r9
				K[9] = r5
			end
			r5 = (0.0 - K[10])
			r9 = (r4 + r5)
			r5 = (0.0 - K[8])
			r1 = (r6 + r5)
			r5 = (0.0 - K[9])
			r11 = (r7 + r5)
			r5 = (r9 * D[4][1])
			r8 = (r9 * D[5][1])
			r10 = fma(r1, D[4][2], r5)
			r5 = (r9 * D[6][1])
			r9 = fma(r1, D[5][2], r8)
			r8 = fma(r11, D[4][3], r10)
			r10 = fma(r1, D[6][2], r5)
			r1 = fma(r11, D[5][3], r9)
			r9 = (0.0 + r8)
			r8 = fma(r11, D[6][3], r10)
			r11 = (0.0 + r1)
			r1 = (r9 * r9)
			r10 = (0.0 + r8)
			r8 = fma(r11, r11, r1)
			r1 = fma(r10, r10, r8)
			r8 = sqrt(r1)
			r1 = (r8 < 0.0010000000474974513)
			r8 = (r3 + 0)
			r5 = (r3 >= 0)
			r12 = (r5 and 1.0 or 0.0)
			K[12] = r9
			K[27] = r11
			K[15] = r10
			if r1 then
				r1 = (r4 * D[6][1])
				r10 = (r4 * D[5][1])
				r11 = (r4 * D[4][1])
				r9 = fma(r6, D[6][2], r1)
				r1 = fma(r6, D[5][2], r10)
				r10 = fma(r6, D[4][2], r11)
				r11 = fma(r7, D[6][3], r9)
				r9 = fma(r7, D[5][3], r1)
				r1 = fma(r7, D[4][3], r10)
				r10 = (0.0 + r11)
				r11 = (0.0 + r9)
				r9 = (0.0 + r1)
				K[12] = r9
				K[27] = r11
				K[15] = r10
			end
			r10 = (K[12] * K[12])
			r11 = fma(r12, (-0.36000001430511475), 0.36000001430511475)
			r9 = fma(r12, (-0.89999997615814209), 0.89999997615814209)
			r1 = (r3 >= 0.14000000059604645)
			r5 = (r1 and 1.0 or 0.0)
			r1 = fma(K[27], K[27], r10)
			r10 = fma(r8, 4.7142854557961842, 0.89999997615814209)
			r13 = (0.0 - r5)
			r14 = fma(r12, r13, r12)
			r12 = fma(K[15], K[15], r1)
			r1 = (r3 >= 0.44999998807907104)
			r13 = (r1 and 1.0 or 0.0)
			r1 = rsq(r12)
			r12 = (r3 + (-0.14000000059604645))
			r15 = fma(r10, r14, r9)
			r10 = (r3 + (-0.44999998807907104))
			r9 = (0.0 - r13)
			r16 = fma(r5, r9, r5)
			r9 = fma(0.83871006506664403, r12, 1.559999942779541)
			r5 = fma(r8, 3.8571425682427942, 0.36000001430511475)
			r8 = (r3 >= 1)
			r3 = (r8 and 1.0 or 0.0)
			r8 = A.ScaleAttr[2]
			r17 = fma(2.1290322363562679, r12, 0.89999997615814209)
			K[13] = (r1 * K[27])
			r12 = fma(r9, r16, r15)
			r15 = fma(0.32727262481185254, r10, 1.8200000524520874)
			r9 = (0.0 - r3)
			r18 = fma(r13, r9, r13)
			K[23] = (r1 * K[15])
			r13 = (0.0 - W[16][3])
			r9 = (K[13] * r13)
			r13 = fma(r5, r14, r11)
			K[18] = (r1 * K[12])
			r1 = fma(r15, r18, r12)
			r12 = (0.0 - W[16][1])
			r15 = (K[23] * r12)
			r12 = fma(0.80000008669766332, r10, 1.559999942779541)
			r10 = (0.0 - W[16][2])
			r11 = (0.0 - r9)
			r9 = fma(K[23], r10, r11)
			r11 = fma(r17, r16, r13)
			r13 = A.ScaleAttr[4]
			r17 = (0.0 - W[16][2])
			r16 = (K[18] * r17)
			r17 = fma(r3, 2, r1)
			r1 = (0.0 - W[16][3])
			r10 = (0.0 - r15)
			r15 = fma(K[18], r1, r10)
			r1 = (r9 * r9)
			r10 = fma(r12, r18, r11)
			r11 = (0.0 - W[16][1])
			r18 = (0.0 - r16)
			r16 = fma(K[13], r11, r18)
			r18 = (r17 * r8)
			r17 = fma(r15, r15, r1)
			r1 = fma(r3, 2, r10)
			K[11] = (r18 * D[3][3])
			r18 = fma(r16, r16, r17)
			r17 = (r2 * r1)
			r2 = rsq(r18)
			K[19] = (r17 * D[3][2])
			r17 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			K[26] = (r9 * r2)
			K[24] = (r15 * r2)
			K[25] = (r16 * r2)
			r16 = fma(r4, r13, r17)
			K[14] = fma(r6, r13, r18)
			r18 = fma(r7, r13, r1)
			r13 = (r16 * D[6][1])
			r7 = (r16 * D[4][1])
			r1 = (r16 * D[5][1])
			r16 = fma(K[14], D[6][2], r13)
			r13 = fma(K[14], D[4][2], r7)
			r7 = fma(K[14], D[5][2], r1)
			r1 = fma(r18, D[6][3], r16)
			r16 = fma(r18, D[4][3], r13)
			r13 = fma(r18, D[5][3], r7)
			K[22] = (r1 + D[6][4])
			K[21] = (r16 + D[4][4])
			K[17] = (r13 + D[5][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0.25, r9)
			r9 = (K[11] * r5)
			r5 = fma(0.5, 0, r8)
			r8 = (K[18] * r9)
			r7 = (K[23] * r9)
			r6 = (K[19] * r5)
			r5 = (K[13] * r9)
			r9 = fma(r6, K[26], r8)
			r8 = fma(r6, K[24], r5)
			r5 = fma(r6, K[25], r7)
			r7 = (0.0 + r9)
			r9 = (0.0 + r8)
			r8 = (r7 * r7)
			r6 = (0.0 + r5)
			r5 = fma(r9, r9, r8)
			r8 = fma(r6, r6, r5)
			r5 = sqrt(r8)
			r10 = (r5 > 0.0)
			r11 = (r6 + K[22])
			r12 = (r7 + K[21])
			r13 = (r9 + K[17])
			r14 = K[14]
			r15 = K[21]
			r16 = r5
			r5 = K[17]
			r17 = K[12]
			r18 = K[27]
			r19 = K[15]
			r20 = r12
			r21 = r13
			r22 = r11
			if r10 then
				r10 = (0.0 < D[2][4])
				if r10 then
					r14 = D[2][4]
				end
				if r10 then
					r23 = (1.0 / r14)
					r15 = r23
				end
				r23 = r15
				if r10 then
					r14 = (r15 * K[12])
					r16 = r14
				end
				r14 = r16
				if r10 then
					r16 = (r15 * K[27])
					r5 = r16
				end
				r16 = r5
				if r10 then
					r5 = (r15 * K[15])
					r23 = r5
				end
				r5 = r23
				if (not r10) then
					r10 = (K[5] + 1.0)
					r23 = ((-0.11247471066569367) * r10)
					r15 = exp2(r23)
					r23 = fma((-12.826839130869992), r15, 12.826839130869992)
					r15 = (0.0 - r23)
					r23 = (r10 + r15)
					r15 = (r23 * 13.333335452609928)
					r23 = (r15 * 0)
					r15 = (r23 * 0)
					r24 = (r23 * (-1))
					r25 = (r23 * 0)
					r23 = ((-0.11247471066569367) * r10)
					r10 = exp2(r23)
					r23 = fma(r10, (-13.333335452609928), 13.333335452609928)
					r10 = fma(r23, K[28], r15)
					r15 = fma(r23, K[20], r24)
					r24 = fma(r23, K[16], r25)
					r25 = (0.0 - K[10])
					r23 = (r10 + r25)
					r10 = (0.0 - K[8])
					r25 = (r15 + r10)
					r10 = (0.0 - K[9])
					r15 = (r24 + r10)
					r24 = (r23 * D[4][1])
					r10 = (r23 * D[5][1])
					r26 = (r23 * D[6][1])
					r23 = fma(r25, D[4][2], r24)
					r24 = fma(r25, D[5][2], r10)
					r10 = fma(r25, D[6][2], r26)
					r25 = fma(r15, D[4][3], r23)
					r23 = fma(r15, D[5][3], r24)
					r24 = fma(r15, D[6][3], r10)
					r10 = (0.0 + r25)
					r25 = (0.0 + r23)
					r23 = (0.0 + r24)
					r17 = r10
					r18 = r25
					r19 = r23
					r5 = r23
					r14 = r10
					r16 = r25
				end
				r25 = (r17 * r17)
				r10 = rsq(r8)
				r8 = fma(r18, r18, r25)
				r25 = fma(r19, r19, r8)
				r8 = (r7 * r10)
				r7 = sqrt(r25)
				r23 = (r9 * r10)
				r9 = (r6 * r10)
				r10 = (r7 > 0.0)
				if r10 then
					r10 = (r5 * 0.5)
					r5 = rsq(r25)
					r25 = (r5 * r17)
					r17 = (r5 * r18)
					r18 = (r8 * r25)
					r25 = (r5 * r19)
					r5 = fma(r23, r17, r18)
					r18 = (r14 * 0.5)
					r14 = fma(r9, r25, r5)
					r25 = (r16 * 0.5)
					r16 = fma(r14, r18, r12)
					r18 = fma(r14, r25, r13)
					r13 = fma(r14, r10, r11)
					r20 = r16
					r21 = r18
					r22 = r13
				end
			end
			r13 = (r20 * W[11][1])
			r18 = (r20 * W[10][1])
			r16 = (r20 * W[9][1])
			r10 = (r20 * W[8][1])
			r20 = fma(r21, W[11][2], r13)
			r13 = fma(r21, W[10][2], r18)
			r18 = fma(r21, W[9][2], r16)
			r16 = fma(r21, W[8][2], r10)
			r21 = fma(r22, W[11][3], r20)
			r20 = fma(r22, W[10][3], r13)
			r13 = fma(r22, W[9][3], r18)
			r18 = fma(r22, W[8][3], r16)
			r22 = (r21 + W[11][4])
			r21 = (r20 + W[10][4])
			r20 = (r13 + W[9][4])
			r13 = (r18 + W[8][4])
			r3 = r13
			r4 = r20
			r1 = r21
			r2 = r22
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

