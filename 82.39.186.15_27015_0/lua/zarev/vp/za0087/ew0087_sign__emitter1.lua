-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_sign__emitter1.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20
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
			r5 = (r4 + (-0.0))
			r4 = clamp(r5, 0.0, 1.0)
			r5 = (r4 + r1)
			r1 = (1.0 / r3)
			r3 = (K[5] * r1)
			r1 = A.RandomAttr[2]
			r4 = (r2 * 2.0)
			r6 = A.RandomAttr[3]
			r7 = floor(r4)
			r4 = (r3 + 0)
			r8 = (r3 >= 0)
			r9 = (r8 and 1.0 or 0.0)
			r8 = (r1 * 2.0)
			r10 = (r2 + r1)
			r11 = floor(r8)
			r8 = (r6 * 2.0)
			r12 = floor(r8)
			r8 = (r7 < 0.0)
			r13 = (r8 and 1.0 or 0.0)
			r8 = (r1 + r6)
			r14 = (r7 > 0.0)
			r7 = (r14 and 1.0 or 0.0)
			r14 = (r2 + r6)
			r15 = (r11 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r13)
			r13 = (r15 + r7)
			r15 = (r11 > 0.0)
			r11 = (r15 and 1.0 or 0.0)
			r15 = (r3 >= 1)
			r3 = (r15 and 1.0 or 0.0)
			r15 = (r12 < 0.0)
			r7 = (r15 and 1.0 or 0.0)
			r15 = (r12 > 0.0)
			r12 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r16)
			r16 = (r15 + r11)
			r15 = fma(r4, (-1), 1)
			r11 = fma(r4, (-1), 1)
			r4 = (0.0 - r7)
			r7 = (r4 + r12)
			r4 = (r16 * 0)
			r16 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r17 = A.InitRotateAttr[3]
			r18 = (0.0 - r3)
			r19 = fma(r9, r18, r9)
			r18 = fma(r10, 0.5, (-0.5))
			r10 = fma(r9, (-1), 1)
			r20 = fma(r14, 0.5, (-0.5))
			r14 = fma(r9, (-1), 1)
			r9 = fma(r8, 0.5, (-0.5))
			r8 = (r18 * 0)
			r18 = (r7 * 0)
			r7 = (r20 * 0)
			r20 = fma(r11, r19, r14)
			r11 = (r13 * 0)
			r13 = (r9 * 0)
			r9 = fma(r8, 2.0, 0)
			r8 = fma(r15, r19, r10)
			r15 = (r9 * r4)
			r19 = fma(r13, 2.0, 0)
			r13 = (r4 * r16)
			r4 = A.ScaleAttr[2]
			r10 = (r11 * r17)
			r14 = fma(r7, 2.0, 0)
			r7 = fma(r3, 0, r20)
			r20 = fma(r15, (-2.0), r9)
			r9 = (r6 + (-0.5))
			r6 = fma(r13, (-2.0), r16)
			r13 = (r18 * r12)
			r16 = fma(r10, (-2.0), r17)
			r17 = (r19 * r18)
			r18 = (r2 + (-0.5))
			r2 = (r1 + (-0.5))
			r1 = (r14 * r11)
			r11 = fma(r13, (-2.0), r12)
			r13 = fma(r17, (-2.0), r19)
			r17 = fma(r18, 0, r6)
			r18 = fma(r9, 6.2831854820251465, r16)
			r9 = fma(r1, (-2.0), r14)
			r14 = fma(r2, 0, r11)
			r2 = fma(r3, 0, r8)
			r8 = fma(r20, K[5], r17)
			r20 = fma(r9, K[5], r18)
			r9 = fma(r13, K[5], r14)
			r13 = (r7 * r4)
			r7 = (r5 * r2)
			r5 = cos(r8)
			K[8] = (r13 * D[3][3])
			r13 = sin(r8)
			r8 = sin(r9)
			K[21] = (r7 * D[3][2])
			r7 = cos(r9)
			r9 = cos(r20)
			r2 = sin(r20)
			r20 = (r5 * r8)
			r4 = (r13 * r8)
			r8 = (r5 * r7)
			K[16] = (r9 * r5)
			K[9] = (r9 * r7)
			K[30] = (0.0 - r2)
			r5 = (r13 * r7)
			K[24] = (r9 * r13)
			K[22] = fma(r2, r8, r4)
			r4 = A.ScaleAttr[4]
			r8 = (K[5] + D[2][4])
			r9 = (0.0 - r20)
			K[19] = fma(r2, r5, r9)
			K[20] = A.LocalVecAttr[1]
			K[15] = A.LocalVecAttr[2]
			K[23] = A.LocalVecAttr[3]
			r5 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			r20 = ((-0.23446521317051744) * r8)
			r13 = exp2(r20)
			r20 = fma((-6.1531303535027346), r13, 6.1531303535027346)
			r13 = (0.0 - r20)
			r20 = (r13 + r8)
			r13 = (r20 * 6.6666677263049641)
			r20 = (r13 * 0.0010000000474974513)
			r13 = (r20 * 0)
			r7 = (r20 * (-1))
			r14 = (r20 * 0)
			r20 = ((-0.23446521317051744) * r8)
			r8 = exp2(r20)
			r20 = fma(r8, (-6.6666677263049641), 6.6666677263049641)
			r8 = fma(r20, K[20], r13)
			r13 = fma(r20, K[15], r7)
			r7 = fma(r20, K[23], r14)
			r20 = (K[5] < 0.0010000000474974513)
			r14 = fma(r8, r4, r5)
			r5 = fma(r13, r4, r9)
			r9 = fma(r7, r4, r2)
			r4 = (r14 * D[6][1])
			r2 = (r14 * D[4][1])
			r18 = (r14 * D[5][1])
			r14 = (K[5] * (-0.23446521317051744))
			r17 = exp2(r14)
			r14 = fma((-6.1531303535027346), r17, 6.1531303535027346)
			r17 = (0.0 - r14)
			r14 = (K[5] + r17)
			r17 = (r14 * 6.6666677263049641)
			r14 = (r17 * 0.0010000000474974513)
			r17 = (r14 * 0)
			r3 = (r14 * (-1))
			r11 = (r14 * 0)
			r14 = (K[5] * (-0.23446521317051744))
			r1 = exp2(r14)
			r14 = fma(r1, (-6.6666677263049641), 6.6666677263049641)
			r1 = fma(r5, D[6][2], r4)
			r4 = fma(r14, K[20], r17)
			r17 = fma(r14, K[15], r3)
			r3 = fma(r14, K[23], r11)
			K[25] = r4
			K[26] = r17
			K[29] = r3
			if r20 then
				r20 = (K[20] * K[20])
				r3 = fma(K[15], K[15], r20)
				r20 = fma(K[23], K[23], r3)
				r3 = rsq(r20)
				r20 = (r3 * K[15])
				r17 = (r3 * K[20])
				r4 = (r3 * K[23])
				r3 = fma(r20, (-0.0010000000474974513), r13)
				r20 = fma(r17, (-0.0010000000474974513), r8)
				r17 = fma(r4, (-0.0010000000474974513), r7)
				K[25] = r20
				K[26] = r3
				K[29] = r17
			end
			r17 = (0.0 - K[25])
			r3 = (r8 + r17)
			r17 = fma(r5, D[4][2], r2)
			r2 = fma(r5, D[5][2], r18)
			r5 = (0.0 - K[26])
			r18 = (r13 + r5)
			r13 = fma(r9, D[6][3], r1)
			r1 = (r3 * D[6][1])
			r5 = (r3 * D[5][1])
			r8 = (r3 * D[4][1])
			r3 = fma(r9, D[5][3], r2)
			r2 = (0.0 - K[29])
			r20 = (r7 + r2)
			r7 = fma(r9, D[4][3], r17)
			r17 = fma(r18, D[6][2], r1)
			r1 = fma(r18, D[5][2], r5)
			r5 = fma(r18, D[4][2], r8)
			K[27] = (r3 + D[5][4])
			K[28] = (r13 + D[6][4])
			K[13] = (r7 + D[4][4])
			K[12] = fma(r20, D[6][3], r17)
			K[11] = fma(r20, D[5][3], r1)
			K[10] = fma(r20, D[4][3], r5)
			K[14] = (0.0 + K[12])
			K[18] = (0.0 + K[11])
			K[17] = (0.0 + K[10])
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
		r3 = 1
		r4 = 0
	else
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 0
			r3 = 1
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
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[8] * r8)
			r8 = (K[21] * r5)
			r5 = (r9 * K[30])
			r7 = (r9 * K[16])
			r6 = fma(r8, K[9], r5)
			r5 = (r9 * K[24])
			r9 = fma(r8, K[22], r7)
			r7 = (0.0 + r6)
			r6 = fma(r8, K[19], r5)
			r5 = (0.0 + r9)
			r9 = (r7 * W[12][1])
			r8 = (r7 * W[13][1])
			r10 = (r7 * W[14][1])
			r7 = (0.0 + r6)
			r6 = fma(r5, W[12][2], r9)
			r9 = fma(r5, W[13][2], r8)
			r8 = fma(r7, W[12][3], r6)
			r6 = fma(r5, W[14][2], r10)
			r10 = fma(r7, W[13][3], r9)
			r9 = (r8 + W[12][4])
			r8 = fma(r7, W[14][3], r6)
			r7 = (r10 + W[13][4])
			r10 = (r9 * r9)
			r6 = (r8 + W[14][4])
			r8 = fma(r7, r7, r10)
			r10 = fma(r6, r6, r8)
			r8 = sqrt(r10)
			r5 = r8
			r11 = (r8 > 0.0)
			r8 = (K[27] + r7)
			r12 = (K[28] + r6)
			r13 = (K[13] + r9)
			r14 = K[12]
			r15 = K[11]
			r16 = K[10]
			r17 = K[17]
			r18 = K[18]
			r19 = K[14]
			r20 = r13
			r21 = r8
			r22 = r12
			if r11 then
				r11 = (0.0 < D[2][4])
				if r11 then
					r5 = D[2][4]
				end
				if r11 then
					r23 = (1.0 / r5)
					r14 = r23
				end
				r23 = r14
				if r11 then
					r5 = (K[17] * r14)
					r15 = r5
				end
				r5 = r15
				if r11 then
					r15 = (K[18] * r14)
					r16 = r15
				end
				r15 = r16
				if r11 then
					r16 = (K[14] * r14)
					r23 = r16
				end
				r16 = r23
				if (not r11) then
					r11 = (K[5] + 1.0)
					r23 = ((-0.23446521317051744) * r11)
					r14 = exp2(r23)
					r23 = fma((-6.1531303535027346), r14, 6.1531303535027346)
					r14 = (0.0 - r23)
					r23 = (r11 + r14)
					r14 = (r23 * 6.6666677263049641)
					r23 = (r14 * 0.0010000000474974513)
					r14 = (r23 * 0)
					r24 = (r23 * (-1))
					r25 = (r23 * 0)
					r23 = ((-0.23446521317051744) * r11)
					r11 = exp2(r23)
					r23 = fma(r11, (-6.6666677263049641), 6.6666677263049641)
					r11 = fma(r23, K[20], r14)
					r14 = fma(r23, K[15], r24)
					r24 = fma(r23, K[23], r25)
					r23 = (0.0 - K[25])
					r25 = (r11 + r23)
					r23 = (0.0 - K[26])
					r11 = (r14 + r23)
					r23 = (0.0 - K[29])
					r14 = (r24 + r23)
					r23 = (r25 * D[4][1])
					r24 = (r25 * D[5][1])
					r26 = (r25 * D[6][1])
					r25 = fma(r11, D[4][2], r23)
					r23 = fma(r11, D[5][2], r24)
					r24 = fma(r11, D[6][2], r26)
					r26 = fma(r14, D[4][3], r25)
					r25 = fma(r14, D[5][3], r23)
					r23 = fma(r14, D[6][3], r24)
					r14 = (0.0 + r26)
					r26 = (0.0 + r25)
					r25 = (0.0 + r23)
					r17 = r14
					r18 = r26
					r19 = r25
					r5 = r14
					r15 = r26
					r16 = r25
				end
				r25 = (r17 * r17)
				r26 = rsq(r10)
				r10 = fma(r18, r18, r25)
				r25 = fma(r19, r19, r10)
				r10 = (r9 * r26)
				r9 = sqrt(r25)
				r14 = (r7 * r26)
				r7 = (r6 * r26)
				r26 = (r9 > 0.0)
				if r26 then
					r26 = (r5 * 5)
					r5 = rsq(r25)
					r25 = (r15 * 5)
					r15 = (r16 * 5)
					r16 = (r5 * r17)
					r17 = (r5 * r18)
					r18 = (r10 * r16)
					r10 = (r5 * r19)
					r19 = fma(r14, r17, r18)
					r18 = fma(r7, r10, r19)
					r10 = fma(r18, r26, r13)
					r26 = fma(r18, r25, r8)
					r25 = fma(r18, r15, r12)
					r20 = r10
					r21 = r26
					r22 = r25
				end
			end
			r25 = (r20 * W[10][1])
			r26 = (r20 * W[11][1])
			r10 = (r20 * W[9][1])
			r18 = (r20 * W[8][1])
			r20 = fma(r21, W[10][2], r25)
			r25 = fma(r21, W[11][2], r26)
			r26 = fma(r21, W[9][2], r10)
			r10 = fma(r21, W[8][2], r18)
			r21 = fma(r22, W[10][3], r20)
			r20 = fma(r22, W[11][3], r25)
			r25 = fma(r22, W[9][3], r26)
			r26 = fma(r22, W[8][3], r10)
			r10 = (r21 + W[10][4])
			r21 = (r20 + W[11][4])
			r20 = (r25 + W[9][4])
			r25 = (r26 + W[8][4])
			r2 = r25
			r4 = r20
			r1 = r10
			r3 = r21
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

