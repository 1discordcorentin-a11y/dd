-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_hit__trail.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r13 = (r5 > 0.0)
			r14 = r5
			r5 = r9
			if r11 then
				r9 = rsq(r2)
				r2 = r9
			else
				r2 = 0
			end
			r9 = r2
			if (not r11) then
				r9 = 0
			end
			K[9] = r9
			if r12 then
				r2 = rsq(r6)
				r14 = r2
			end
			r2 = r14
			if (not r12) then
				r2 = 0
			end
			K[11] = r2
			if r13 then
				r14 = rsq(r10)
				r5 = r14
			end
			r14 = r5
			if r11 then
				r5 = (r9 * D[8][1])
				K[22] = r5
			else
				K[22] = 0
			end
			if r11 then
				r5 = (r9 * D[9][1])
				K[12] = r5
			else
				K[12] = 0
			end
			if r12 then
				r5 = (r2 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[10] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r8 + r7)
			K[18] = r5
			if r11 then
				r11 = (r9 * D[10][1])
				K[9] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r13) then
				r14 = 0
			end
			K[14] = r14
			if r13 then
				r12 = (r14 * D[8][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r13 then
				r12 = (r14 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r13 then
				r13 = (r14 * D[10][3])
				K[14] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r4 + r13)
			r2 = (r13 + r14)
			r9 = (r4 + r14)
			r5 = fma(r12, 0.5, (-0.5))
			r12 = fma(r2, 0.5, (-0.5))
			r2 = fma(r9, 0.5, (-0.5))
			r9 = (r13 * 2.0)
			r7 = floor(r9)
			r9 = (r11 < 0.0)
			r8 = (r9 and 1.0 or 0.0)
			r9 = (r3 + 0)
			r6 = (r11 > 0.0)
			r11 = (r6 and 1.0 or 0.0)
			r6 = (r3 + (-0.50999999046325684))
			r15 = (r14 * 2.0)
			r16 = fma(r9, 2.411764788380133, 0)
			r17 = floor(r15)
			r15 = fma(r9, 2.411764788380133, 0)
			r18 = fma(r9, 2.411764788380133, 0)
			r9 = (0.0 - r8)
			r8 = (r9 + r11)
			r9 = (r3 + (-0.79000002145767212))
			r11 = fma(r6, 1.3928569375860675, 1.2300000190734863)
			r19 = fma(r6, 1.3928569375860675, 1.2300000190734863)
			r20 = (r7 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r6, 1.3928569375860675, 1.2300000190734863)
			r6 = (r7 > 0.0)
			r7 = (r6 and 1.0 or 0.0)
			r6 = fma(0.33333361716500409, r9, 1.6200000047683716)
			r22 = fma(0.33333361716500409, r9, 1.6200000047683716)
			r23 = (r17 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r17 > 0.0)
			r17 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r21)
			r21 = (r23 + r7)
			r23 = (r3 >= 0)
			r7 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.50999999046325684)
			r25 = (r23 and 1.0 or 0.0)
			r23 = fma(0.33333361716500409, r9, 1.6200000047683716)
			r9 = (0.0 - r24)
			r24 = (r9 + r17)
			r17 = fma(r7, 0, 0)
			r9 = fma(r7, 0, 0)
			r26 = (r1 * (-0.036525840746621956))
			r27 = (0.0 - r25)
			r28 = fma(r7, r27, r7)
			r27 = (r3 >= 0.79000002145767212)
			r29 = (r27 and 1.0 or 0.0)
			r27 = fma(r7, 0, 0)
			r7 = (r2 * 0)
			r2 = A.InitRotateAttr[1]
			r30 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r32 = fma(r16, r28, r17)
			r17 = exp2(r26)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = fma(r15, r28, r27)
			r27 = (r5 * 0)
			r5 = (r12 * 0)
			r12 = fma(r18, r28, r9)
			r28 = (0.0 - r29)
			r18 = fma(r25, r28, r25)
			r25 = (0.0 - r3)
			r28 = fma(r29, r25, r29)
			r29 = (r21 * 1)
			r21 = fma(r27, 2.0, 0)
			r27 = fma(r5, 2.0, 0)
			r5 = (r24 * 1)
			r24 = fma(r19, r18, r26)
			r19 = A.ScaleAttr[2]
			r26 = fma(r17, (-40.000038147009036), 40.000038147009036)
			r17 = fma(r11, r18, r32)
			r11 = fma(r20, r18, r12)
			r20 = A.ScaleAttr[3]
			r12 = fma(r22, r28, r24)
			r22 = (r21 * r29)
			r24 = (r27 * r5)
			r18 = (r8 * 1)
			r8 = fma(r6, r28, r17)
			r6 = A.ScaleAttr[4]
			r17 = (r29 * r2)
			r29 = fma(r23, r28, r11)
			r28 = fma(r22, (-2.0), r21)
			r21 = A.LocalVecAttr[1]
			r22 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r23 = fma(r24, (-2.0), r27)
			r24 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r32 = A.LocalPosAttr[3]
			r25 = fma(r7, 2.0, 0)
			r7 = (r18 * r31)
			r9 = (r1 + D[2][4])
			r1 = (r5 * r30)
			r5 = fma(r17, (-2.0), r2)
			r2 = (r4 + (-0.5))
			r4 = (r25 * r18)
			r18 = fma(r7, (-2.0), r31)
			r7 = (r14 + (-0.5))
			r14 = (r9 * r9)
			r31 = fma(r1, (-2.0), r30)
			r1 = fma(r2, 1.0471975803375244, r5)
			r2 = (r13 + (-0.5))
			r13 = fma(r4, (-2.0), r25)
			r4 = fma(r7, 1.0471975803375244, r18)
			r18 = (r14 * 0)
			r14 = fma(r3, 1.690000057220459, r8)
			r8 = fma(r3, 1.690000057220459, r12)
			r12 = fma(r2, 6.2831854820251465, r31)
			r2 = fma(r28, r26, r1)
			r28 = fma(r3, 1.690000057220459, r29)
			r3 = fma(r13, r26, r4)
			r4 = (r18 * 0.5)
			r13 = (r4 * (-1))
			r4 = (r18 * 0.5)
			r29 = (r4 * 0)
			r4 = (r18 * 0.5)
			r18 = (r4 * 0)
			r4 = fma(r23, r26, r12)
			r12 = (r10 * r14)
			r14 = (r8 * r19)
			r19 = (r28 * r20)
			r28 = cos(r3)
			r20 = fma(r9, r21, r18)
			r18 = cos(r2)
			r21 = sin(r2)
			K[8] = (r12 * D[3][2])
			r12 = sin(r3)
			K[26] = (r14 * D[3][3])
			r14 = cos(r4)
			K[28] = (r19 * D[3][4])
			r19 = sin(r4)
			r4 = fma(r9, r22, r13)
			r13 = fma(r9, r11, r29)
			r9 = fma(r20, r6, r24)
			r24 = fma(r4, r6, r27)
			r27 = fma(r13, r6, r32)
			K[15] = (r28 * r18)
			K[16] = (0.0 - r12)
			r32 = (r18 * r14)
			r13 = (r21 * r19)
			K[13] = (r28 * r14)
			r6 = (r21 * r14)
			K[29] = (r28 * r21)
			r21 = (r18 * r19)
			K[24] = fma(r12, r32, r13)
			K[17] = (r28 * r19)
			K[19] = fma(r12, r13, r32)
			r13 = (0.0 - r6)
			K[30] = fma(r12, r21, r13)
			r13 = (0.0 - r21)
			K[25] = fma(r12, r6, r13)
			r12 = (r9 * D[5][1])
			r6 = (r9 * D[4][1])
			r13 = (r9 * D[6][1])
			r9 = fma(r24, D[4][2], r6)
			r6 = fma(r24, D[6][2], r13)
			r13 = fma(r24, D[5][2], r12)
			r12 = fma(r27, D[4][3], r9)
			r9 = fma(r27, D[6][3], r6)
			r6 = fma(r27, D[5][3], r13)
			K[21] = (r12 + D[4][4])
			K[23] = (r6 + D[5][4])
			K[20] = (r9 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-0.20000000298023224), r6)
			r6 = (K[8] * r8)
			r8 = (K[26] * r5)
			r5 = (K[28] * r7)
			r7 = (r8 * K[16])
			r9 = (r8 * K[15])
			r10 = fma(r6, K[13], r7)
			r7 = (r8 * K[29])
			r11 = fma(r6, K[24], r9)
			r9 = fma(r5, K[17], r10)
			r10 = (0.0 * r8)
			r8 = fma(K[30], r5, r11)
			r11 = fma(r6, K[25], r7)
			r7 = (0.0 + r9)
			r9 = fma(0.0, r6, r10)
			r10 = (0.0 + r8)
			r8 = fma(K[19], r5, r11)
			r11 = (r7 * K[22])
			r6 = fma(0.0, r5, r9)
			r9 = (r7 * K[12])
			r5 = fma(r10, K[10], r11)
			r11 = (0.0 + r8)
			r8 = (r7 * K[9])
			r7 = fma(r10, K[18], r9)
			r9 = fma(r11, K[27], r5)
			r5 = (r6 + 1.0)
			r6 = fma(r10, K[11], r8)
			r10 = fma(r11, K[7], r7)
			r7 = fma(K[21], r5, r9)
			r9 = fma(r11, K[14], r6)
			r11 = fma(K[23], r5, r10)
			r10 = (r7 * W[0][1])
			r6 = fma(K[20], r5, r9)
			r9 = (r7 * W[1][1])
			r5 = (r7 * W[2][1])
			r8 = fma(r11, W[0][2], r10)
			r10 = (r7 * W[9][1])
			r12 = (r7 * W[8][1])
			r13 = fma(r11, W[1][2], r9)
			r9 = fma(r11, W[2][2], r5)
			r5 = fma(r6, W[0][3], r8)
			r8 = (r7 * W[3][1])
			r14 = fma(r11, W[8][2], r12)
			r12 = fma(r6, W[1][3], r13)
			r13 = fma(r6, W[2][3], r9)
			r9 = (r5 + W[0][4])
			r5 = fma(r11, W[3][2], r8)
			r8 = fma(r6, W[8][3], r14)
			r14 = (r12 + W[1][4])
			r12 = (r13 + W[2][4])
			r13 = (r9 * W[7][1])
			r15 = fma(r6, W[3][3], r5)
			r5 = (r9 * W[6][1])
			r9 = (r12 + 0.25)
			r12 = fma(r14, W[7][2], r13)
			r13 = (r8 + W[8][4])
			r8 = (r15 + W[3][4])
			r15 = fma(r14, W[6][2], r5)
			r5 = fma(r9, W[7][3], r12)
			r12 = (r7 * W[11][1])
			r7 = fma(r9, W[6][3], r15)
			r15 = fma(r11, W[9][2], r10)
			r10 = fma(r8, W[7][4], r5)
			r5 = fma(r11, W[11][2], r12)
			r12 = (1.0 / r10)
			r10 = fma(r8, W[6][4], r7)
			r8 = fma(r6, W[9][3], r15)
			r15 = fma(r6, W[11][3], r5)
			r5 = (r8 + W[9][4])
			r8 = (r15 + W[11][4])
			r15 = (r10 * r12)
			r12 = (r15 * r8)
			r3 = r13
			r2 = r5
			r1 = r12
			r4 = r8
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

