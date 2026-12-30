-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_charge__dust1.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r6)
			r9 = (r7 > 0.0)
			r7 = sqrt(r8)
			r10 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r11 = mn(0.0, r4)
			if r9 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = (r7 > 0.0)
			r7 = r2
			if r10 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = (r11 + (-0.0))
			r11 = clamp(r2, 0.0, 1.0)
			r2 = r6
			if (not r9) then
				r7 = 0
			end
			K[14] = r7
			if (not r10) then
				r2 = 0
			end
			K[28] = r2
			if r12 then
				r6 = rsq(r8)
				r8 = r6
			else
				r8 = 0
			end
			r6 = r8
			if r9 then
				r8 = (r7 * D[8][1])
				K[34] = r8
			else
				K[34] = 0
			end
			if r9 then
				r8 = (r7 * D[9][1])
				K[20] = r8
			else
				K[20] = 0
			end
			if r10 then
				r8 = (r2 * D[8][2])
				r13 = r8
			else
				r13 = 0
			end
			K[10] = r13
			if r10 then
				r13 = (r2 * D[9][2])
				r8 = r13
			else
				r8 = 0
			end
			r13 = (r11 + r5)
			K[15] = r8
			if r9 then
				r9 = (r7 * D[10][1])
				K[14] = r9
			end
			if r10 then
				r9 = (r2 * D[10][2])
				K[28] = r9
			end
			if (not r10) then
				K[15] = 0
			end
			if (not r10) then
				K[10] = 0
			end
			if (not r12) then
				r6 = 0
			end
			K[16] = r6
			if r12 then
				r10 = (r6 * D[8][3])
				K[13] = r10
			else
				K[13] = 0
			end
			if r12 then
				r10 = (r6 * D[9][3])
				K[7] = r10
			else
				K[7] = 0
			end
			if r12 then
				r12 = (r6 * D[10][3])
				K[16] = r12
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r10 = (r4 * 2.0)
			r9 = floor(r10)
			r10 = (r12 * 2.0)
			r2 = floor(r10)
			r10 = (r4 + r12)
			r7 = (r12 + r6)
			r8 = (r4 + r6)
			r11 = fma(r10, 0.5, (-0.5))
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = (r6 * 2.0)
			r5 = floor(r8)
			r8 = (r3 + 0)
			r14 = (r10 * 0)
			r10 = (r9 < 0.0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = (r7 * 0)
			r7 = (r9 > 0.0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = fma(r8, (-0.28999996185302734), 1.0099999904632568)
			r16 = (r2 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r2 > 0.0)
			r2 = (r16 and 1.0 or 0.0)
			r16 = (r5 < 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r15)
			r15 = (r16 + r9)
			r9 = (r5 > 0.0)
			r5 = (r9 and 1.0 or 0.0)
			r9 = fma(r8, (-0.28999996185302734), 1.0099999904632568)
			r16 = A.ScaleAttr[2]
			r19 = (r3 >= 0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(r8, (-0.28999996185302734), 1.0099999904632568)
			r8 = (0.0 - r17)
			r17 = (r8 + r2)
			r2 = (r3 >= 1)
			r3 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r18)
			r18 = (r2 + r5)
			r2 = A.ScaleAttr[3]
			r5 = fma(r20, (-1.0099999904632568), 1.0099999904632568)
			r8 = (r11 * 0)
			r11 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = fma(r20, (-1.0099999904632568), 1.0099999904632568)
			r24 = fma(r20, (-1.0099999904632568), 1.0099999904632568)
			r25 = (0.0 - r20)
			r26 = fma(r3, r25, r20)
			r25 = fma(r14, 2.0, (-0.061086524277925491))
			r14 = fma(r8, 2.0, 0)
			r8 = fma(r10, 2.0, 0)
			r10 = (r17 * 0)
			r17 = fma(r7, r26, r24)
			r24 = fma(r9, r26, r23)
			r23 = fma(r19, r26, r5)
			r26 = A.ScaleAttr[4]
			r5 = (r15 * 0)
			r15 = fma(r3, 0.72000002861022949, r17)
			r17 = fma(r3, 0.72000002861022949, r24)
			r24 = fma(r3, 0.72000002861022949, r23)
			r23 = (r18 * 0)
			r18 = (r14 * r10)
			r3 = (r15 * r16)
			r15 = (r13 * r17)
			r13 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r19 = (r10 * r11)
			r10 = (r24 * r2)
			r24 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r7 = (r1 + D[2][4])
			r20 = (r5 * r22)
			r27 = fma(r19, (-2.0), r11)
			r11 = fma(r18, (-2.0), r14)
			r14 = (r8 * r5)
			r5 = (r23 * r21)
			r18 = fma(r20, (-2.0), r22)
			r20 = (r25 * r23)
			r23 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = fma(r14, (-2.0), r8)
			r8 = fma(r5, (-2.0), r21)
			r5 = fma(r20, (-2.0), r25)
			r25 = fma(r23, 0, r27)
			r23 = fma(r4, 0, r18)
			r4 = (r12 + (-0.5))
			r12 = (r7 * (-1/0))
			r18 = exp2(r12)
			r12 = fma((-0), r18, 0)
			r18 = (0.0 - r12)
			r12 = (r7 + r18)
			r18 = (r12 * 1)
			r12 = (r18 * 0)
			r18 = (r12 * 0)
			r27 = (r12 * (-1))
			r20 = (r12 * 0)
			r12 = (r7 * (-1/0))
			r7 = exp2(r12)
			r12 = fma(r7, (-1), 1)
			r7 = fma(r4, 0, r8)
			r8 = fma(r12, r13, r18)
			r18 = fma(r6, r1, r23)
			r6 = fma(r11, r1, r25)
			r25 = fma(r12, r17, r27)
			r17 = fma(r12, r16, r20)
			r20 = fma(r5, r1, r7)
			r5 = fma(r8, r26, r24)
			K[19] = (r3 * D[3][3])
			r3 = fma(r25, r26, r2)
			r2 = cos(r18)
			r25 = fma(r17, r26, r9)
			r26 = cos(r6)
			r9 = sin(r6)
			r6 = (r5 * D[6][1])
			r17 = sin(r20)
			r24 = (r5 * D[4][1])
			r8 = cos(r20)
			r20 = (r5 * D[5][1])
			K[22] = (r15 * D[3][2])
			K[8] = (r10 * D[3][4])
			r10 = fma(r3, D[6][2], r6)
			r6 = sin(r18)
			r18 = fma(r3, D[4][2], r24)
			r24 = fma(r3, D[5][2], r20)
			K[30] = (r2 * r26)
			r20 = (r26 * r17)
			r3 = (r9 * r8)
			r15 = fma(r25, D[4][3], r18)
			r18 = (r26 * r8)
			K[33] = (r2 * r8)
			K[12] = (r2 * r9)
			r8 = (r9 * r17)
			K[18] = (r2 * r17)
			r17 = (0.0 - r20)
			K[21] = fma(r6, r3, r17)
			K[31] = (0.0 - r6)
			r17 = (0.0 - r3)
			K[17] = fma(r6, r20, r17)
			r17 = fma(r25, D[5][3], r24)
			K[27] = (r15 + D[4][4])
			K[26] = fma(r6, r18, r8)
			K[23] = fma(r6, r8, r18)
			K[25] = (r17 + D[5][4])
			r17 = (0.0 - W[17][1])
			r6 = (K[27] + r17)
			r17 = fma(r25, D[6][3], r10)
			r25 = (0.0 - W[17][2])
			r10 = (K[25] + r25)
			r25 = (r6 * r6)
			K[32] = (r17 + D[6][4])
			r17 = fma(r10, r10, r25)
			r25 = (0.0 - W[17][3])
			r10 = (K[32] + r25)
			r25 = fma(r10, r10, r17)
			r10 = sqrt(r25)
			r25 = mn(r10, 0.5)
			K[29] = (r25 * 2)
			K[24] = (0.0 - K[27])
			K[11] = (0.0 - K[25])
			K[9] = (0.0 - K[32])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r5)
			r5 = (K[22] * r8)
			r8 = (K[8] * r7)
			r7 = (r6 * K[31])
			r9 = (r6 * K[30])
			r10 = fma(r5, K[33], r7)
			r7 = fma(r5, K[26], r9)
			r9 = (r6 * K[12])
			r11 = fma(K[18], r8, r10)
			r10 = fma(K[17], r8, r7)
			r7 = fma(r5, K[21], r9)
			r9 = (0.0 + r11)
			r11 = (0.0 * r6)
			r6 = (0.0 + r10)
			r10 = fma(K[23], r8, r7)
			r7 = (r9 * K[34])
			r12 = fma(0.0, r5, r11)
			r5 = (r9 * K[20])
			r11 = (0.0 + r10)
			r10 = fma(r6, K[10], r7)
			r7 = fma(0.0, r8, r12)
			r8 = (r9 * K[14])
			r9 = fma(r6, K[15], r5)
			r5 = fma(r11, K[13], r10)
			r10 = (r7 + 1.0)
			r7 = fma(r6, K[28], r8)
			r8 = fma(r11, K[7], r9)
			r9 = fma(K[27], r10, r5)
			r5 = fma(r11, K[16], r7)
			r11 = fma(K[25], r10, r8)
			r8 = (K[24] + r9)
			r9 = fma(K[32], r10, r5)
			r10 = (K[11] + r11)
			r11 = fma(K[29], r8, K[27])
			r8 = (K[9] + r9)
			r9 = fma(K[29], r10, K[25])
			r10 = (r11 * W[0][1])
			r5 = fma(K[29], r8, K[32])
			r8 = (r11 * W[1][1])
			r7 = (r11 * W[2][1])
			r6 = fma(r9, W[0][2], r10)
			r10 = (r11 * W[9][1])
			r12 = (r11 * W[8][1])
			r13 = fma(r9, W[1][2], r8)
			r8 = fma(r9, W[2][2], r7)
			r7 = fma(r5, W[0][3], r6)
			r6 = (r11 * W[3][1])
			r14 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[8][2], r12)
			r12 = fma(r5, W[1][3], r13)
			r13 = fma(r5, W[2][3], r8)
			r8 = (r7 + W[0][4])
			r7 = fma(r9, W[3][2], r6)
			r6 = fma(r5, W[9][3], r14)
			r14 = fma(r5, W[8][3], r10)
			r10 = (r12 + W[1][4])
			r12 = (r13 + W[2][4])
			r13 = (r8 * W[7][1])
			r15 = fma(r5, W[3][3], r7)
			r7 = (r8 * W[6][1])
			r8 = (r6 + W[9][4])
			r6 = (r14 + W[8][4])
			r4 = r8
			r8 = (r12 + 0)
			r2 = r6
			r6 = fma(r10, W[7][2], r13)
			r13 = (r15 + W[3][4])
			r15 = fma(r10, W[6][2], r7)
			r10 = (r11 * W[11][1])
			r11 = fma(r8, W[7][3], r6)
			r6 = fma(r8, W[6][3], r15)
			r8 = fma(r9, W[11][2], r10)
			r9 = fma(r13, W[7][4], r11)
			r11 = (1.0 / r9)
			r9 = fma(r13, W[6][4], r6)
			r6 = fma(r5, W[11][3], r8)
			r5 = (r6 + W[11][4])
			r3 = r5
			r6 = (r9 * r11)
			r11 = (r5 * r6)
			r1 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

