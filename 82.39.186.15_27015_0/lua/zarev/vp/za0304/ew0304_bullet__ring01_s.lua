-- oink.industries
-- lua source: lua/zarev/vp/za0304/ew0304_bullet__ring01_s.lua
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
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[12] = r7
			if (not r2) then
				r5 = 0
			end
			K[18] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[24] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[12] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[18] = r11
			end
			if (not r2) then
				K[24] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[3]
			r11 = A.RandomAttr[2]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r2 * 2.0)
			r10 = (r11 * 2.0)
			r12 = floor(r5)
			r5 = floor(r10)
			r10 = (r12 < 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (r12 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r7 < 0.0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r13 = (r7 > 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.33000001311302185))
			r14 = (r5 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (r5 > 0.0)
			r5 = (r14 and 1.0 or 0.0)
			r14 = fma(r10, 1.8000000447034827, 0.62999999523162842)
			r16 = fma(r10, 1.8000000447034827, 0.62999999523162842)
			r17 = fma(r10, 1.8000000447034827, 0.62999999523162842)
			r10 = (0.0 - r9)
			r9 = (r10 + r12)
			r10 = (r11 + r2)
			r12 = (r4 + r11)
			r18 = (0.0 - r6)
			r6 = (r18 + r7)
			r7 = fma(0.10447760330964137, r13, 0.93000000715255737)
			r18 = fma(0.10447760330964137, r13, 0.93000000715255737)
			r19 = (r3 + (-0.10000000149011612))
			r20 = fma(0.10447760330964137, r13, 0.93000000715255737)
			r13 = (0.0 - r15)
			r15 = (r13 + r5)
			r5 = (r3 >= 0)
			r13 = (r5 and 1.0 or 0.0)
			r5 = fma(r10, 0.5, (-0.5))
			r10 = fma(r12, 0.5, (-0.5))
			r12 = fma(r19, 0.52173912480107354, 0.81000000238418579)
			r21 = fma(r19, 0.52173912480107354, 0.81000000238418579)
			r22 = fma(r19, 0.52173912480107354, 0.81000000238418579)
			r19 = (r3 >= 0.10000000149011612)
			r23 = (r19 and 1.0 or 0.0)
			r19 = (r4 + r2)
			r24 = fma(r13, (-0.62999999523162842), 0.62999999523162842)
			r25 = fma(r13, (-0.62999999523162842), 0.62999999523162842)
			r26 = (r10 * 0)
			r10 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r29 = fma(r19, 0.5, (-0.5))
			r19 = (0.0 - r23)
			r30 = fma(r13, r19, r13)
			r19 = (r3 >= 0.33000001311302185)
			r31 = (r19 and 1.0 or 0.0)
			r19 = fma(r13, (-0.62999999523162842), 0.62999999523162842)
			r13 = (r5 * 0)
			r5 = (r29 * 0)
			r29 = fma(r16, r30, r24)
			r24 = (0.0 - r31)
			r16 = fma(r23, r24, r23)
			r24 = fma(r14, r30, r19)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = fma(r17, r30, r25)
			r25 = fma(r26, 2.0, 0)
			r26 = (r15 * 0)
			r15 = fma(r13, 2.0, 0)
			r13 = fma(r5, 2.0, 0)
			r5 = fma(r12, r16, r24)
			r12 = (0.0 - r3)
			r24 = fma(r31, r12, r31)
			r31 = fma(r21, r16, r29)
			r29 = (r9 * 0)
			r9 = A.ScaleAttr[3]
			r21 = fma(r22, r16, r14)
			r22 = (r25 * r26)
			r16 = (r6 * 0)
			r6 = fma(r7, r24, r5)
			r7 = fma(r18, r24, r31)
			r31 = (r15 * r29)
			r18 = fma(r20, r24, r21)
			r24 = A.ScaleAttr[2]
			r21 = fma(r22, (-2.0), r25)
			r25 = (r26 * r10)
			r26 = (r16 * r28)
			r22 = (r29 * r27)
			r29 = fma(r31, (-2.0), r15)
			r31 = (r13 * r16)
			r16 = fma(r25, (-2.0), r10)
			r10 = fma(r26, (-2.0), r28)
			r26 = fma(r22, (-2.0), r27)
			r22 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r11 + (-0.5))
			r11 = fma(r31, (-2.0), r13)
			r13 = fma(r3, 1, r7)
			r7 = fma(r22, 0, r16)
			r16 = A.ScaleAttr[4]
			r22 = fma(r4, 0, r10)
			r10 = fma(r2, 6.2831854820251465, r26)
			r2 = (r1 + D[2][4])
			r26 = fma(r3, 1, r6)
			r6 = fma(r3, 1, r18)
			r18 = fma(r21, r1, r7)
			r21 = fma(r11, r1, r22)
			r22 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r3 = fma(r29, r1, r10)
			r29 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r4 = (r13 * r24)
			r24 = (r8 * r26)
			r26 = sin(r21)
			K[28] = (r4 * D[3][3])
			r4 = cos(r21)
			r21 = cos(r18)
			r8 = sin(r18)
			r18 = cos(r3)
			r13 = (r6 * r9)
			r9 = sin(r3)
			K[22] = (r24 * D[3][2])
			r24 = ((-0.029146317580716615) * r2)
			r3 = exp2(r24)
			r24 = fma((-49.498363421199251), r3, 49.498363421199251)
			r3 = (0.0 - r24)
			r24 = (r3 + r2)
			r3 = (r24 * 50.000047683761295)
			r24 = (r3 * 0)
			r3 = (r24 * 0)
			r6 = (r24 * (-1))
			r31 = (r24 * 0)
			r24 = ((-0.029146317580716615) * r2)
			r2 = exp2(r24)
			r24 = fma(r2, (-50.000047683761295), 50.000047683761295)
			r2 = fma(r24, r22, r3)
			K[14] = (0.0 - r26)
			K[9] = (r4 * r18)
			K[10] = (r4 * r21)
			K[11] = (r13 * D[3][4])
			r13 = (r21 * r18)
			r3 = (r8 * r9)
			r22 = fma(r24, r11, r6)
			r6 = (r21 * r9)
			K[15] = fma(r26, r13, r3)
			r21 = (r8 * r18)
			K[21] = (r4 * r9)
			K[17] = (r4 * r8)
			r8 = fma(r24, r7, r31)
			r24 = fma(r2, r16, r29)
			r29 = (0.0 - r21)
			K[19] = fma(r26, r6, r29)
			r29 = (0.0 - r6)
			K[30] = fma(r26, r21, r29)
			r29 = fma(r8, r16, r1)
			K[25] = fma(r26, r3, r13)
			r3 = fma(r22, r16, r10)
			r10 = (r24 * D[4][1])
			r16 = (r24 * D[6][1])
			r22 = (r24 * D[5][1])
			r24 = fma(r3, D[4][2], r10)
			r10 = fma(r3, D[6][2], r16)
			r16 = fma(r3, D[5][2], r22)
			r3 = fma(r29, D[4][3], r24)
			r24 = fma(r29, D[5][3], r16)
			K[20] = (r3 + D[4][4])
			r3 = fma(r29, D[6][3], r10)
			K[26] = (r24 + D[5][4])
			K[16] = (r3 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[28] * r8)
			r8 = (K[22] * r6)
			r6 = (r5 * K[14])
			r9 = fma(r8, K[9], r6)
			r6 = (r5 * K[10])
			r10 = (K[11] * r7)
			r7 = fma(r8, K[15], r6)
			r6 = fma(r10, K[21], r9)
			r9 = (r5 * K[17])
			r11 = fma(K[19], r10, r7)
			r7 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[30], r9)
			r9 = (0.0 + r11)
			r11 = (r7 * K[29])
			r12 = fma(0.0, r8, r6)
			r8 = fma(K[25], r10, r5)
			r5 = fma(r9, K[23], r11)
			r11 = (r7 * K[8])
			r6 = (0.0 + r8)
			r8 = fma(0.0, r10, r12)
			r10 = (r7 * K[27])
			r7 = fma(r9, K[7], r11)
			r11 = fma(r6, K[24], r5)
			r5 = (r8 + 1.0)
			r8 = fma(r9, K[12], r10)
			r10 = fma(r6, K[13], r7)
			r7 = fma(K[20], r5, r11)
			r11 = fma(r6, K[18], r8)
			r8 = fma(K[26], r5, r10)
			r10 = (r7 * W[0][1])
			r6 = (r7 * W[1][1])
			r9 = fma(K[16], r5, r11)
			r11 = (r7 * W[2][1])
			r5 = (r7 * W[9][1])
			r12 = fma(r8, W[0][2], r10)
			r10 = fma(r8, W[1][2], r6)
			r6 = (r7 * W[3][1])
			r13 = fma(r8, W[2][2], r11)
			r11 = fma(r8, W[9][2], r5)
			r5 = fma(r9, W[0][3], r12)
			r12 = fma(r9, W[1][3], r10)
			r10 = fma(r8, W[3][2], r6)
			r6 = fma(r9, W[2][3], r13)
			r13 = fma(r9, W[9][3], r11)
			r11 = (r5 + W[0][4])
			r5 = (r12 + W[1][4])
			r12 = fma(r9, W[3][3], r10)
			r10 = (r6 + W[2][4])
			r6 = (r13 + W[9][4])
			r13 = (r11 * W[7][1])
			r14 = (r11 * W[6][1])
			r11 = (r12 + W[3][4])
			r12 = (r10 + 0.20000000298023224)
			r10 = fma(r5, W[7][2], r13)
			r13 = fma(r5, W[6][2], r14)
			r14 = (r7 * W[11][1])
			r5 = (r7 * W[8][1])
			r7 = fma(r12, W[7][3], r10)
			r10 = fma(r12, W[6][3], r13)
			r13 = fma(r8, W[11][2], r14)
			r14 = fma(r8, W[8][2], r5)
			r8 = fma(r11, W[7][4], r7)
			r7 = fma(r11, W[6][4], r10)
			r11 = (1.0 / r8)
			r8 = fma(r9, W[11][3], r13)
			r13 = fma(r9, W[8][3], r14)
			r14 = (r8 + W[11][4])
			r8 = (r13 + W[8][4])
			r13 = (r7 * r11)
			r7 = (r13 * r14)
			r3 = r8
			r2 = r6
			r1 = r7
			r4 = r14
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

