-- oink.industries
-- lua source: lua/zarev/vp/za0337/ew0337_claw__after_glow_0.lua
local H = ...
local clamp = H.clamp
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
			r4 = A.EmtMat0Attr[2]
			r2 = A.EmtMat0Attr[3]
			r5 = A.EmtMat1Attr[2]
			r6 = A.EmtMat1Attr[3]
			r7 = A.EmtMat2Attr[2]
			r8 = A.EmtMat2Attr[3]
			r9 = (r4 * r4)
			r10 = A.RandomAttr[1]
			r11 = (r2 * r2)
			r12 = fma(r5, r5, r9)
			r9 = fma(r6, r6, r11)
			r11 = fma(r7, r7, r12)
			r12 = sqrt(r11)
			r13 = fma(r8, r8, r9)
			r9 = sqrt(r13)
			r14 = mn(0.0, r10)
			r10 = (r14 + (-0.0))
			r14 = clamp(r10, 0.0, 1.0)
			r10 = (r12 > 0.0)
			r12 = A.ScaleAttr[1]
			r15 = (r9 > 0.0)
			r9 = r12
			if r10 then
				r16 = rsq(r11)
				r11 = r16
			else
				r11 = 0
			end
			r16 = r11
			if r15 then
				r11 = rsq(r13)
				r13 = r11
			else
				r13 = 0
			end
			r11 = r13
			if (not r10) then
				r16 = 0
			end
			r13 = r16
			if (not r15) then
				r11 = 0
			end
			r17 = (r14 + r12)
			r12 = r11
			if (not r15) then
				r9 = 0
			end
			r14 = r9
			if r10 then
				r9 = (r16 * r7)
				r18 = r9
			else
				r18 = 0
			end
			r9 = r18
			if r10 then
				r19 = (r16 * r5)
				r20 = r19
			else
				r20 = 0
			end
			r19 = r20
			if r10 then
				r10 = (r16 * r4)
				r13 = r10
			end
			r10 = r13
			if r15 then
				r16 = (r11 * r8)
				r14 = r16
			end
			if r15 then
				r16 = (r11 * r6)
				r21 = r16
			else
				r21 = 0
			end
			if r15 then
				r15 = (r11 * r2)
				r12 = r15
			end
			r15 = (1.0 / r3)
			r3 = (r1 * r15)
			r1 = A.EmtMat2Attr[1]
			r15 = A.LocalDiffAttr[1]
			r11 = A.LocalDiffAttr[2]
			r16 = A.LocalDiffAttr[3]
			r22 = A.EmtMat0Attr[1]
			r23 = (r3 + 0)
			r24 = A.EmtMat1Attr[1]
			r25 = (r15 * r1)
			r26 = (r15 * r22)
			r27 = fma(r7, r11, r25)
			r25 = (r15 * r24)
			r15 = fma(r4, r11, r26)
			r26 = fma(r8, r16, r27)
			r27 = fma(r5, r11, r25)
			r11 = (0.0 + r26)
			r26 = fma(r2, r16, r15)
			r15 = fma(r6, r16, r27)
			r27 = (r11 + 9.99999997E-07)
			r11 = (0.0 + r26)
			r26 = (0.0 + r15)
			r15 = (r27 * r20)
			r16 = (r11 * r11)
			r25 = (r26 * r18)
			r28 = fma(r26, r26, r16)
			r16 = (r15 == r25)
			r25 = (r3 >= 1)
			r15 = (r25 and 1.0 or 0.0)
			r25 = fma(r27, r27, r28)
			r28 = rsq(r25)
			r25 = A.ScaleAttr[2]
			if r16 then
				r29 = fma(r12, 0.0010000000474974513, r13)
				r10 = r29
			end
			if r16 then
				r29 = fma(r14, 0.0010000000474974513, r18)
				r9 = r29
			end
			K[11] = (r26 * r28)
			r26 = (r3 >= 0)
			r3 = (r26 and 1.0 or 0.0)
			if r16 then
				r16 = fma(r21, 0.0010000000474974513, r20)
				r19 = r16
			end
			K[14] = (r27 * r28)
			K[15] = (r11 * r28)
			r28 = (0.0 - r9)
			r11 = (K[11] * r28)
			r28 = fma(r3, (-1), 1)
			r27 = fma(r3, (-1), 1)
			r16 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r26 = fma(r3, (-1), 1)
			r29 = (0.0 - r15)
			r18 = fma(r3, r29, r3)
			r3 = fma(r23, 0.48000001907348633, 1)
			r29 = fma(r23, 0.48000001907348633, 1)
			r14 = (0.0 - r10)
			r13 = (K[14] * r14)
			r14 = (0.0 - r19)
			r12 = (0.0 - r11)
			r11 = fma(K[14], r14, r12)
			r12 = (0.0 - r19)
			r19 = (K[15] * r12)
			r12 = fma(r23, 0.48000001907348633, 1)
			r23 = A.ScaleAttr[3]
			r14 = fma(r3, r18, r26)
			r26 = fma(r29, r18, r27)
			r27 = (0.0 - r9)
			r9 = (0.0 - r13)
			r13 = fma(K[15], r27, r9)
			r9 = (r11 * r11)
			r27 = (0.0 - r10)
			r10 = (0.0 - r19)
			r19 = fma(K[11], r27, r10)
			r10 = fma(r12, r18, r28)
			r12 = fma(r15, 1.4800000190734863, r14)
			r14 = fma(r15, 1.4800000190734863, r26)
			r26 = fma(r13, r13, r9)
			r9 = fma(r15, 1.4800000190734863, r10)
			r15 = (r12 * r25)
			r25 = (r17 * r14)
			r14 = A.EmtMat2Attr[4]
			r17 = fma(r19, r19, r26)
			r26 = (r1 * r16)
			r1 = rsq(r17)
			r17 = (r24 * r16)
			r24 = A.EmtMat0Attr[4]
			K[8] = (r15 * D[3][3])
			K[10] = (r25 * D[3][2])
			r25 = (r22 * r16)
			r16 = fma(r7, r21, r26)
			r7 = (r9 * r23)
			r9 = fma(r5, r21, r17)
			r5 = A.EmtMat1Attr[4]
			r17 = fma(r4, r21, r25)
			r25 = fma(r8, r20, r16)
			K[9] = (r19 * r1)
			K[20] = (r7 * D[3][4])
			K[13] = (r11 * r1)
			K[17] = (r13 * r1)
			r13 = fma(r6, r20, r9)
			r9 = (K[11] * K[9])
			r6 = fma(r2, r20, r17)
			r17 = (K[14] * K[13])
			r2 = (0.0 - r9)
			K[7] = fma(K[14], K[17], r2)
			K[18] = (r6 + r24)
			r24 = (K[15] * K[17])
			r6 = (0.0 - r17)
			K[19] = fma(K[15], K[9], r6)
			K[21] = (r13 + r5)
			K[12] = (r25 + r14)
			r14 = (0.0 - r24)
			K[16] = fma(K[11], K[13], r14)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r5)
			r5 = (K[10] * r8)
			r8 = (r6 * K[15])
			r9 = (K[20] * r7)
			r7 = (r6 * K[11])
			r10 = fma(r5, K[13], r8)
			r8 = (r6 * K[14])
			r6 = fma(r5, K[17], r7)
			r7 = fma(r9, K[7], r10)
			r10 = fma(r5, K[9], r8)
			r8 = fma(r9, K[19], r6)
			r6 = (K[18] + r7)
			r7 = fma(r9, K[16], r10)
			r10 = (K[21] + r8)
			r8 = (0.0 + r6)
			r6 = (K[12] + r7)
			r7 = (0.0 + r10)
			r10 = (r8 * W[11][1])
			r9 = (r8 * W[10][1])
			r5 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = (0.0 + r6)
			r6 = fma(r7, W[11][2], r10)
			r10 = fma(r7, W[10][2], r9)
			r9 = fma(r7, W[9][2], r5)
			r5 = fma(r7, W[8][2], r11)
			r11 = fma(r8, W[11][3], r6)
			r6 = fma(r8, W[10][3], r10)
			r10 = fma(r8, W[9][3], r9)
			r9 = fma(r8, W[8][3], r5)
			r5 = (r11 + W[11][4])
			r11 = (r6 + W[10][4])
			r6 = (r10 + W[9][4])
			r10 = (r9 + W[8][4])
			r4 = r10
			r2 = r6
			r1 = r11
			r3 = r5
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

