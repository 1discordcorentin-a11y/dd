-- oink.industries
-- lua source: lua/zarev/vp/za0304/ew0304_impact__shockring01.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			if r10 then
				r12 = rsq(r4)
				r4 = r12
			else
				r4 = 0
			end
			r12 = r4
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r7 = r5
			else
				r7 = 0
			end
			r5 = r7
			r7 = (r9 + (-0.0))
			r9 = clamp(r7, 0.0, 1.0)
			if (not r11) then
				r4 = 0
			end
			K[12] = r4
			if (not r8) then
				r5 = 0
			end
			K[10] = r5
			r7 = (r9 + r2)
			if r10 then
				r2 = (r12 * D[8][1])
				K[29] = r2
			else
				K[29] = 0
			end
			if r10 then
				r2 = (r12 * D[9][1])
				K[18] = r2
			else
				K[18] = 0
			end
			if r11 then
				r2 = (r4 * D[8][2])
				K[23] = r2
			else
				K[23] = 0
			end
			if r11 then
				r2 = (r4 * D[9][2])
				K[28] = r2
			else
				K[28] = 0
			end
			if r8 then
				r2 = (r5 * D[8][3])
				r9 = r2
			else
				r9 = 0
			end
			K[26] = r9
			if r8 then
				r9 = (r5 * D[9][3])
				K[25] = r9
			else
				K[25] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[12] = r11
			end
			if r8 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r8) then
				K[26] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r6 + r8)
			r4 = (r6 * 2.0)
			r10 = floor(r4)
			r4 = (r8 + r11)
			r12 = (r6 + r11)
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r4, 0.5, (-0.5))
			r4 = fma(r12, 0.5, (-0.5))
			r12 = (r10 < 0.0)
			r2 = (r12 and 1.0 or 0.0)
			r12 = (r10 > 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = (r11 * 2.0)
			r13 = floor(r12)
			r12 = (r8 * 2.0)
			r14 = floor(r12)
			r12 = (r3 + (-0.23999999463558197))
			r15 = (0.0 - r2)
			r2 = (r15 + r10)
			r15 = (r3 + 0)
			r10 = (r13 > 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = fma(r12, 0.19230773418965338, 0.87000000476837158)
			r17 = fma(r12, 0.76923070750998446, 0.68000000715255737)
			r18 = fma(r12, 0.19230773418965338, 0.87000000476837158)
			r12 = (r13 < 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = fma(0.37500014745941096, r15, 0.77999997138977051)
			r19 = (r14 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(1.4166667132327964, r15, 0.34000000357627869)
			r21 = (r14 > 0.0)
			r14 = (r21 and 1.0 or 0.0)
			r21 = fma(0.37500014745941096, r15, 0.77999997138977051)
			r15 = (r3 >= 0)
			r22 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r13)
			r13 = (r15 + r16)
			r16 = (r3 + (-0.5))
			r15 = (r3 >= 0.23999999463558197)
			r23 = (r15 and 1.0 or 0.0)
			r15 = (r9 * 0)
			r9 = (r5 * 0)
			r5 = (r4 * 0)
			r4 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (0.0 - r20)
			r20 = (r26 + r14)
			r26 = fma(r22, (-0.77999997138977051), 0.77999997138977051)
			r14 = fma(r16, 0.15999996662139893, 0.92000001668930054)
			r27 = fma(r16, 0.24000000953674316, 0.87999999523162842)
			r28 = fma(r16, 0.15999996662139893, 0.92000001668930054)
			r16 = fma(r22, (-0.77999997138977051), 0.77999997138977051)
			r29 = (0.0 - r23)
			r30 = fma(r22, r29, r22)
			r29 = (r3 >= 0.5)
			r31 = (r29 and 1.0 or 0.0)
			r29 = fma(r22, (-0.34000000357627869), 0.34000000357627869)
			r22 = (r20 * 0)
			r20 = (r3 >= 1)
			r3 = (r20 and 1.0 or 0.0)
			r20 = fma(r12, r30, r16)
			r12 = (0.0 - r31)
			r16 = fma(r23, r12, r23)
			r12 = fma(r19, r30, r29)
			r19 = fma(r21, r30, r26)
			r21 = fma(r15, 2.0, 0)
			r15 = fma(r9, 2.0, 0)
			r9 = (0.0 - r3)
			r26 = fma(r31, r9, r31)
			r9 = fma(r10, r16, r20)
			r20 = fma(r5, 2.0, 0)
			r5 = (r2 * 0)
			r2 = fma(r17, r16, r12)
			r17 = (r13 * 0)
			r13 = fma(r18, r16, r19)
			r18 = A.ScaleAttr[2]
			r19 = (r21 * r22)
			r16 = fma(r14, r26, r9)
			r14 = (r22 * r4)
			r22 = (r20 * r5)
			r9 = fma(r27, r26, r2)
			r27 = (r5 * r25)
			r5 = (r17 * r24)
			r2 = (r11 + (-0.5))
			r11 = fma(r14, (-2.0), r4)
			r4 = A.ScaleAttr[3]
			r14 = (r15 * r17)
			r17 = (r8 + (-0.5))
			r8 = fma(r27, (-2.0), r25)
			r27 = fma(r5, (-2.0), r24)
			r5 = (r6 + (-0.5))
			r6 = fma(r22, (-2.0), r20)
			r22 = fma(r2, 0, r8)
			r2 = fma(r14, (-2.0), r15)
			r14 = fma(r17, 6.2831854820251465, r27)
			r17 = fma(r19, (-2.0), r21)
			r19 = fma(r5, 0, r11)
			r11 = fma(r3, 1, r9)
			r9 = fma(r28, r26, r13)
			r26 = fma(r6, r1, r22)
			r6 = fma(r2, r1, r14)
			r14 = fma(r3, 1, r16)
			r16 = fma(r17, r1, r19)
			r17 = (r11 * r18)
			r18 = fma(r3, 1, r9)
			r3 = cos(r26)
			r9 = (r7 * r14)
			r7 = sin(r26)
			r26 = cos(r6)
			K[8] = (r17 * D[3][3])
			r17 = sin(r6)
			r6 = (r18 * r4)
			r4 = cos(r16)
			r18 = sin(r16)
			K[14] = (r9 * D[3][2])
			K[13] = (r6 * D[3][4])
			r6 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			K[11] = (r3 * r26)
			K[16] = (0.0 - r7)
			K[15] = (r3 * r4)
			r14 = (r4 * r26)
			r11 = (r18 * r17)
			r19 = (r4 * r17)
			K[24] = (r3 * r17)
			K[22] = fma(r7, r14, r11)
			r17 = (r18 * r26)
			K[20] = (r3 * r18)
			K[21] = fma(r7, r11, r14)
			r14 = (0.0 - r17)
			K[9] = fma(r7, r19, r14)
			r14 = (0.0 - r19)
			K[7] = fma(r7, r17, r14)
			r14 = (r6 * D[4][1])
			r17 = (r6 * D[6][1])
			r7 = (r6 * D[5][1])
			r6 = fma(r9, D[4][2], r14)
			r14 = fma(r9, D[6][2], r17)
			r17 = fma(r9, D[5][2], r7)
			r9 = fma(r16, D[4][3], r6)
			r6 = fma(r16, D[5][3], r17)
			K[19] = (r9 + D[4][4])
			r9 = fma(r16, D[6][3], r14)
			K[30] = (r6 + D[5][4])
			K[17] = (r9 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-0.5), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[8] * r8)
			r8 = (K[14] * r6)
			r6 = (r5 * K[16])
			r9 = (K[13] * r7)
			r7 = fma(r8, K[11], r6)
			r6 = (r5 * K[15])
			r10 = fma(K[24], r9, r7)
			r7 = fma(r8, K[22], r6)
			r6 = (r5 * K[20])
			r11 = (0.0 + r10)
			r10 = (0.0 * r5)
			r5 = fma(K[9], r9, r7)
			r7 = fma(r8, K[7], r6)
			r6 = (r11 * K[29])
			r12 = fma(0.0, r8, r10)
			r10 = (0.0 + r5)
			r5 = fma(K[21], r9, r7)
			r7 = (r11 * K[18])
			r8 = fma(r10, K[23], r6)
			r6 = (0.0 + r5)
			r5 = fma(0.0, r9, r12)
			r9 = (r11 * K[27])
			r11 = fma(r10, K[28], r7)
			r7 = fma(r6, K[26], r8)
			r8 = (r5 + 1.0)
			r5 = fma(r10, K[12], r9)
			r9 = fma(r6, K[25], r11)
			r11 = fma(K[19], r8, r7)
			r7 = fma(r6, K[10], r5)
			r6 = fma(K[30], r8, r9)
			r9 = (r11 * W[11][1])
			r5 = (r11 * W[10][1])
			r10 = (r11 * W[9][1])
			r12 = (r11 * W[8][1])
			r11 = fma(K[17], r8, r7)
			r7 = fma(r6, W[11][2], r9)
			r9 = fma(r6, W[10][2], r5)
			r5 = fma(r6, W[9][2], r10)
			r10 = fma(r6, W[8][2], r12)
			r6 = fma(r11, W[11][3], r7)
			r7 = fma(r11, W[10][3], r9)
			r9 = fma(r11, W[9][3], r5)
			r5 = fma(r11, W[8][3], r10)
			r11 = (r6 + W[11][4])
			r6 = (r7 + W[10][4])
			r7 = (r9 + W[9][4])
			r9 = (r5 + W[8][4])
			r3 = r9
			r2 = r7
			r1 = r6
			r4 = r11
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

