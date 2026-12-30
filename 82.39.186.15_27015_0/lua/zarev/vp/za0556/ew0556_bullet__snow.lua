-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_bullet__snow.lua
local H = ...
local abs = H.abs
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[4] = (r1 >= r3)
		K[5] = (not K[4])
		if K[4] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[4] then
			r4 = (r2 * 5.0)
			K[21] = f2i(r4)
		else
			K[21] = 0
		end
		if (not K[5]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (r1 + 5)
			r5 = A.ScaleAttr[1]
			r6 = (r4 * 1)
			r7 = fma(r2, 0.10000000000000001, r6)
			r6 = (r7 * 6.28318548)
			r2 = floor(r7)
			r8 = cos(r6)
			r6 = (0.0 - r2)
			r2 = (r7 + r6)
			r6 = fma(r8, 0.5, 0.5)
			r8 = (r2 >= 0.5)
			r7 = (r8 and 1.0 or 0.0)
			r8 = fma(r2, (-0.5), 1.0)
			r2 = fma(r6, (-0.5), 1.0)
			r6 = fma(r7, (-0.5), 0.5)
			r7 = abs(r8)
			r8 = (r7 + (-0.0))
			r7 = (r2 * 1)
			r2 = mn(0.0, r4)
			r9 = (0.0 - r6)
			r6 = (r9 + 1.0)
			r9 = fma(0, r8, r7)
			r8 = (r2 + (-0.0))
			r2 = clamp(r8, 0.0, 1.0)
			r8 = abs(r6)
			r6 = (r8 + (-0.0))
			r8 = (r2 + r5)
			r5 = fma(0, r6, r9)
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r2 = (r4 * 2.0)
			r7 = floor(r2)
			r2 = (r9 * 2.0)
			r10 = floor(r2)
			r2 = (r6 * 2.0)
			r11 = floor(r2)
			r2 = (r7 < 0.0)
			r12 = (r2 and 1.0 or 0.0)
			r2 = (r3 + 0)
			r13 = (r7 > 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = fma(r2, 0.69230774521122507, 0.5899999737739563)
			r14 = (0.0 - r12)
			r12 = (r14 + r7)
			r7 = (r3 + (-0.51999998092651367))
			r14 = (r10 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = fma(r2, 0.69230774521122507, 0.5899999737739563)
			r2 = (r10 > 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (r3 + (-0.82999998331069946))
			r16 = (r11 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma((-1.4516128536069557), r7, 0.94999998807907104)
			r18 = fma((-1.4516128536069557), r7, 0.94999998807907104)
			r7 = (r4 + r6)
			r19 = (r11 > 0.0)
			r11 = (r19 and 1.0 or 0.0)
			r19 = fma((-2.94117618184604), r2, 0.5)
			r20 = (r4 + r9)
			r21 = (r9 + r6)
			r22 = fma((-2.94117618184604), r2, 0.5)
			r2 = fma(r7, 0.5, (-0.5))
			r7 = (0.0 - r17)
			r17 = (r7 + r11)
			r11 = (r1 * (-0.014499555797527194))
			r1 = fma(r20, 0.5, (-0.5))
			r20 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r24 = (0.0 - r15)
			r15 = (r24 + r10)
			r24 = (r3 >= 0)
			r10 = (r24 and 1.0 or 0.0)
			r24 = fma(r21, 0.5, (-0.5))
			r21 = (r3 >= 0.51999998092651367)
			r25 = (r21 and 1.0 or 0.0)
			r21 = (r2 * 0.052359879016876221)
			r2 = fma(r10, (-0.5899999737739563), 0.5899999737739563)
			r26 = fma(r10, (-0.5899999737739563), 0.5899999737739563)
			r27 = (r12 * 1)
			r12 = (r3 >= 0.82999998331069946)
			r28 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r25)
			r29 = fma(r10, r12, r10)
			r10 = fma(r21, 2.0, 0.052359879016876221)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = (r1 * 0)
			r1 = (0.0 - r28)
			r12 = fma(r25, r1, r25)
			r1 = fma(r13, r29, r2)
			r13 = fma(r14, r29, r26)
			r26 = (r10 * r27)
			r29 = (r15 * 1)
			r15 = (r24 * 0)
			r24 = (r27 * r23)
			r27 = (r17 * 1)
			r17 = fma(r16, r12, r1)
			r16 = (0.0 - r3)
			r1 = fma(r28, r16, r28)
			r16 = fma(r18, r12, r13)
			r12 = (r29 * r20)
			r18 = exp2(r11)
			r11 = fma(r24, (-2.0), r23)
			r24 = fma(r21, 2.0, 0)
			r21 = fma(r15, 2.0, 0)
			r15 = (r27 * r7)
			r23 = fma(r19, r1, r17)
			r17 = A.ScaleAttr[2]
			r19 = fma(r22, r1, r16)
			r1 = fma(r12, (-2.0), r20)
			r20 = (r6 + (-0.5))
			r6 = (r24 * r29)
			r29 = (r21 * r27)
			r27 = (r4 + (-0.5))
			r4 = fma(r15, (-2.0), r7)
			r7 = (r9 + (-0.5))
			r9 = fma(r20, 6.2831854820251465, r11)
			r11 = fma(r18, (-100.00009536752259), 100.00009536752259)
			r18 = fma(r26, (-2.0), r10)
			r10 = fma(r6, (-2.0), r24)
			r24 = A.LocalDiffAttr[1]
			r6 = A.LocalDiffAttr[2]
			r26 = A.LocalDiffAttr[3]
			r20 = fma(r29, (-2.0), r21)
			r21 = fma(r27, 0, r1)
			r1 = fma(r7, 0, r4)
			r7 = (r5 * D[3][2])
			r4 = fma(r3, 0, r23)
			r23 = fma(r3, 0, r19)
			r19 = (r5 * D[3][3])
			r5 = fma(r18, r11, r9)
			r18 = fma(r10, r11, r21)
			r21 = fma(r20, r11, r1)
			r11 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r10 = (r4 * r7)
			r7 = (r23 * r19)
			r19 = sin(r5)
			K[13] = (r8 * r10)
			r8 = cos(r5)
			r5 = sin(r18)
			K[11] = (r7 * r17)
			r17 = cos(r18)
			r18 = sin(r21)
			r7 = cos(r21)
			r21 = A.EmtMat1Attr[1]
			r10 = A.EmtMat1Attr[2]
			r23 = A.EmtMat1Attr[3]
			r4 = A.EmtMat1Attr[4]
			K[14] = (r8 * r17)
			r9 = (r5 * r18)
			r3 = (r17 * r7)
			K[7] = (r8 * r7)
			K[20] = (0.0 - r19)
			r27 = (r17 * r18)
			r17 = (r5 * r7)
			K[24] = (r8 * r5)
			K[9] = fma(r19, r3, r9)
			r9 = A.EmtMat0Attr[1]
			K[8] = A.EmtMat0Attr[2]
			r3 = A.EmtMat0Attr[3]
			r8 = A.EmtMat0Attr[4]
			r5 = (0.0 - r27)
			K[12] = fma(r19, r17, r5)
			r17 = A.EmtMat2Attr[1]
			r5 = A.EmtMat2Attr[2]
			r19 = A.EmtMat2Attr[3]
			r27 = A.EmtMat2Attr[4]
			r7 = (r17 * r11)
			r18 = (r21 * r11)
			r29 = (r9 * r11)
			r11 = (r24 * r17)
			r17 = (r24 * r21)
			r21 = fma(r10, r20, r18)
			r18 = fma(K[8], r20, r29)
			r29 = (r24 * r9)
			r9 = fma(r5, r20, r7)
			r7 = fma(r6, r5, r11)
			r5 = fma(r23, r1, r21)
			r21 = fma(r3, r1, r18)
			r18 = fma(r6, r10, r17)
			r10 = fma(r6, K[8], r29)
			r29 = fma(r19, r1, r9)
			r9 = fma(r26, r19, r7)
			K[19] = (r5 + r4)
			K[23] = (r21 + r8)
			r8 = fma(r26, r23, r18)
			r23 = fma(r26, r3, r10)
			K[15] = (r29 + r27)
			K[6] = (0.0 + r9)
			K[25] = (0.0 + r8)
			K[22] = (0.0 + r23)
			r23 = (0.0 - W[17][1])
			r8 = (K[23] + r23)
			r23 = (0.0 - W[17][2])
			r9 = (K[19] + r23)
			r23 = (r8 * r8)
			r8 = fma(r9, r9, r23)
			r23 = (0.0 - W[17][3])
			r9 = (K[15] + r23)
			r23 = fma(r9, r9, r8)
			r9 = sqrt(r23)
			r23 = mn(r9, 2)
			K[16] = (r23 * 0.5)
			K[10] = (0.0 - K[23])
			K[18] = (0.0 - K[15])
			K[17] = (0.0 - K[19])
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
		if K[4] then
			r1 = i2f(K[21])
		end
		if (not K[5]) then
			r2 = 0
			r3 = 1
			r4 = 0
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
			if (not r7) then
				r5 = (-0.5)
			end
			if (not r8) then
				r8 = (-0.5)
			else
				r8 = 0.5
			end
			r7 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r5)
			r5 = (K[11] * r7)
			r7 = (K[13] * r8)
			r8 = (r5 * K[20])
			r6 = (r5 * K[14])
			r9 = fma(r7, K[7], r8)
			r8 = (r5 * K[24])
			r5 = fma(r7, K[9], r6)
			r6 = (0.0 + r9)
			r9 = fma(r7, K[12], r8)
			r7 = (0.0 + r5)
			r5 = (r6 * W[12][1])
			r8 = (r6 * W[13][1])
			r10 = (0.0 + r9)
			r9 = fma(r7, W[12][2], r5)
			r5 = (r6 * W[14][1])
			r6 = fma(r7, W[13][2], r8)
			r8 = fma(r10, W[12][3], r9)
			r9 = fma(r7, W[14][2], r5)
			r7 = fma(r10, W[13][3], r6)
			r6 = (r8 + W[12][4])
			r8 = fma(r10, W[14][3], r9)
			r10 = (r7 + W[13][4])
			r7 = (r6 * r6)
			r9 = (r8 + W[14][4])
			r8 = fma(r10, r10, r7)
			r7 = fma(r9, r9, r8)
			r8 = sqrt(r7)
			r5 = (K[19] + r10)
			r11 = (K[23] + r6)
			r12 = (r8 > 0.0)
			r8 = (K[15] + r9)
			r13 = K[8]
			r14 = K[12]
			r15 = r11
			r16 = r8
			r17 = r5
			if r12 then
				r12 = (K[22] * K[22])
				r18 = rsq(r7)
				r7 = (K[6] + 9.99999997E-07)
				r19 = (0.0 < D[2][4])
				r20 = fma(K[25], K[25], r12)
				r12 = fma(r7, r7, r20)
				r20 = (r6 * r18)
				r6 = sqrt(r12)
				r21 = (r10 * r18)
				r10 = (r9 * r18)
				r9 = r6
				if r19 then
					r13 = K[22]
				end
				r18 = r13
				if r19 then
					r14 = r7
				end
				r13 = (r6 > 0.0)
				r6 = r14
				if r19 then
					r9 = K[25]
				end
				r14 = r9
				if (not r19) then
					r19 = (K[22] * K[22])
					r9 = A.LocalVecAttr[1]
					r22 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[25], K[25], r19)
					r19 = fma(r7, r7, r24)
					r24 = rsq(r19)
					r19 = (r9 * r9)
					r9 = (K[25] * r24)
					r25 = (r7 * r24)
					r26 = fma(r22, r22, r19)
					r19 = (K[22] * r24)
					r24 = fma(r23, r23, r26)
					r23 = sqrt(r24)
					r24 = (r9 * r23)
					r9 = (r19 * r23)
					r19 = (r25 * r23)
					r6 = r19
					r18 = r9
					r14 = r24
				end
				if r13 then
					r13 = (r6 * 0.10000000149011612)
					r6 = rsq(r12)
					r12 = (K[22] * r6)
					r24 = (K[25] * r6)
					r9 = (r7 * r6)
					r6 = (r18 * 0.10000000149011612)
					r18 = (r12 * r20)
					r12 = fma(r24, r21, r18)
					r18 = (r14 * 0.10000000149011612)
					r14 = fma(r9, r10, r12)
					r12 = fma(r14, r6, r11)
					r6 = fma(r14, r18, r5)
					r5 = fma(r14, r13, r8)
					r15 = r12
					r16 = r5
					r17 = r6
				end
			end
			r6 = (K[10] + r15)
			r15 = (K[18] + r16)
			r16 = (K[17] + r17)
			r17 = fma(K[16], r6, K[23])
			r6 = fma(K[16], r16, K[19])
			r16 = (r17 * W[11][1])
			r5 = fma(K[16], r15, K[15])
			r15 = (r17 * W[10][1])
			r12 = (r17 * W[9][1])
			r13 = (r17 * W[8][1])
			r17 = fma(r6, W[11][2], r16)
			r16 = fma(r6, W[10][2], r15)
			r15 = fma(r6, W[9][2], r12)
			r12 = fma(r6, W[8][2], r13)
			r6 = fma(r5, W[11][3], r17)
			r17 = fma(r5, W[10][3], r16)
			r16 = fma(r5, W[9][3], r15)
			r15 = fma(r5, W[8][3], r12)
			r5 = (r6 + W[11][4])
			r6 = (r17 + W[10][4])
			r17 = (r16 + W[9][4])
			r16 = (r15 + W[8][4])
			r2 = r16
			r4 = r17
			r1 = r6
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

